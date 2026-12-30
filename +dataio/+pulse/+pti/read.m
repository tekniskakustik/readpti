


function [success, y] = read(filepath, options)

arguments (Input)
    filepath               char    {mustBeFile}
    options.HeaderOnly     logical              = false
    options.IgnoreXMLError logical              = false
end

arguments (Output)
    success logical
    y
end


% create file buffer object for <filepath>, assume little-endian
FILE = tamara.file.buffer(filepath, 'l');


% read first four characters
str = FILE.read(4, 'int8=>int8');
if ~isequal(str, int8([66; 75; 83; 85]))
    success = false;
    y = 'Failed to read pre-header, file is not a B&K Pulse PTI file?';
    return
end


HEADER_DONE = false;
CURRENT_SECTION = int8(0); % 0 = init, 1 = general section, 2 = channel information
PREVIOUS_SECTION = int8(-1);
y = dataio.pulse.pti.data(); % get empty data object


while ~HEADER_DONE
    str = strtrim(FILE.getl);

    if strcmpi(str, '[SETUP START]')
        CURRENT_SECTION = int8(1);
        continue

    elseif strcmpi(str, '[SETUP STOP]')
        HEADER_DONE = true;
        continue

    elseif tamara.char.match_start(str, '[Channel', IgnoreCase = true)
        CURRENT_SECTION = int8(2);
        CURRENT_CHANNEL = int32(sscanf(str, '[Channel%u]', 1));
        y.ChannelInfo(CURRENT_CHANNEL) = dataio.pulse.pti.channel();
        y.ChannelInfo(CURRENT_CHANNEL).Index = CURRENT_CHANNEL;
        continue

    end

    switch CURRENT_SECTION
        case 1 % general info
            S = y;
            if PREVIOUS_SECTION ~= CURRENT_SECTION
                P = fieldnames(struct(S));
                PREVIOUS_SECTION = CURRENT_SECTION;
            end

        case 2 % channel info
            S = y.ChannelInfo(CURRENT_CHANNEL);
            if PREVIOUS_SECTION ~= CURRENT_SECTION
                P = properties(S);
                PREVIOUS_SECTION = CURRENT_SECTION;
            end

        otherwise
            continue

    end

    C = extractString(str);
    if numel(C) ~= 2
        continue
    end

    if any(strcmpi(P, C{1}))
        if isinteger(S.(C{1}))
            S.(C{1}) = sscanf(C{2}, '%d', 1);

        elseif isnumeric(S.(C{1}))
            S.(C{1}) = sscanf(strrep(C{2}, ',', '.'), '%f', 1);

        elseif ischar(S.(C{1}))
            S.(C{1}) = C{2};

        end
    end
end


if options.HeaderOnly
    success = true;
    return
end


temp_filepath = tempname();
fid_temp = fopen(temp_filepath, 'W');
if fid_temp < 0
    success = false;
    return
end


FILE.seek(y.RECInfoSectionPos, -1);
str = FILE.read(y.RECInfoSectionSize, 'int8=>int8');
if numel(str) > 6 && isequal(str(1:6), [239; 187; 191; 60; 63; 120])
    str(1:3) = [];
end
fwrite(fid_temp, str, 'int8');
fclose(fid_temp);
F = parfeval(backgroundPool, @readstruct, 1, temp_filepath, 'FileType', 'xml');


INDEX_DATA_START = double(y.RECInfoSectionSize + y.RECInfoSectionPos + y.OffsetStartSample) + 20;
FILE.seek(INDEX_DATA_START, -1);


num_ch = double(y.NoChannels);
num_val = double(y.OffsetStopSample - y.OffsetStartSample);
data = zeros(num_val, num_ch, 'single');
filesize = double(machine.getSize(filepath));


if y.DataBitSize == 16 && ...
        filesize < INDEX_DATA_START + num_val*num_ch*4 && filesize > INDEX_DATA_START + num_val*num_ch*2 % 16-bit pti-file | not any known metadata indicate bitdepth correctly :(

    bytes_per_sample = 2; % 16-bit
    y.DataBitSize = 16;

else
    bytes_per_sample = 4; % 24-bit as 32-bit values
    y.DataBitSize = 24;

end


idx_counter = ones(1, num_ch, 'double');
try
    if bytes_per_sample == 2
        K = [y.ChannelInfo.CorrectionFactor];
        precision = 'int16=>double';

    else % 24-bit pti-file
        K = [y.ChannelInfo.CorrectionFactor] / (2^16-1);
        precision = 'int32=>double';

    end

    while all(idx_counter(1) < num_val)
        header = FILE.read([8, 1], 'int16=>double');
        offset = header(2);
        blocksize = header(1) - offset;

        FILE.seek(-16, 0); % rewind to start of header, in order to read all channels at once

        vals = FILE.read([blocksize+offset, num_ch], precision);
        n = size(vals, 1) - offset;

        data(idx_counter(1):idx_counter(1)+n-1, :) = vals(offset+1:end, :) .* K;
        idx_counter(1) = idx_counter(1) + n;
    end

    y.TimeSignal = data;

catch err182
    if ~isdeployed
        assignin('base', 'err182', err182)
    end
    delete(FILE);
    success = false;
    return

end


delete(FILE);


try
    tamara.future.waitfor(F, 2)
    y.XML = F.fetchOutputs;
    success = true;
catch
    if ~options.IgnoreXMLError
        success = false;
    else
        success = true;
    end
end
delete(F);
delete(temp_filepath);


end % end of main function

% -------------------------------------------------------------------------
% -------------------------------------------------------------------------


function y = extractString(str)

arguments (Output)
    y cell
end


[y, ~] = regexp(str, '=', 'split', 'match');

end

% -------------------------------------------------------------------------


