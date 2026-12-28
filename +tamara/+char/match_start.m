


function y = match_start(str, pat, options)

arguments (Input)
    str
    pat
    options.IgnoreCase logical = true
end

arguments (Output)
    y logical
end


if iscell(str) || iscell(pat)
    if iscell(str) && iscell(pat)
        y = contains(str, pat);
        return
    elseif iscell(str)
        y = false(size(str));
        for count = 1:numel(str)
            str_tmp = str{count};
            if ~ischar(str_tmp)
                error('tamara:char:match_start:unsupported_datatype', 'Inputs must be char or char cell array.')
            else
                n = numel(pat);
                if options.IgnoreCase
                    y(count) = strncmpi(str_tmp, pat, n);
                else
                    y(count) = strncmp(str_tmp, pat, n);
                end
            end
        end
    else
        y = false(size(pat));
        for count = 1:numel(pat)
            pat_temp = pat{count};
            if ~ischar(pat_temp)
                error('tamara:char:match_start:unsupported_datatype', 'Inputs must be char or char cell array.')
            else
                n = numel(pat_temp);
                if options.IgnoreCase
                    y(count) = strncmpi(str, pat_temp, n);
                else
                    y(count) = strncmp(str, pat_temp, n);
                end
            end
        end
    end

elseif ischar(str) && ischar(pat)
    n = numel(pat);

    if n > numel(str)
        y = false;
        return
    end

    if options.IgnoreCase
        y = strncmpi(str, pat, n);
    else
        y = strncmp(str, pat, n);
    end

else
    error('tamara:char:match_start:unsupported_datatype', 'Inputs must be char or char cell array.')

end

end


