


classdef buffer < handle

    properties (SetAccess = private)
        Filepath char
        Filesize int64
    end


    properties (Hidden = true, SetAccess = private)
        Data    int8
        Index   int64 = -1 % zero-indexed position of "file"
        Length  int64 = 0
        Newline char  = char.empty()
    end


    methods
        function obj = buffer(filepath, machineformat)

            arguments (Input)
                filepath      char {mustBeCharScalar,mustBeFile}
                machineformat char                               = 'l'
            end

            arguments (Output)
                obj
            end


            obj.Filesize = machine.getSize(filepath);

            fid = fopen(filepath, 'r', machineformat);
            if fid == 0
                error('tamara:file:buffer:fopen', 'Failed to open file %s.', filepath)
            end

            obj.Data = fread(fid, 'int8=>int8');

            status = fclose(fid);
            if status ~= 0
                error('tamara:file:buffer:fclose', 'Failed to close file %s.', filepath)
            end

            obj.Length = numel(obj.Data);

            obj.Filepath = filepath;

            obj.Index = 0;

        end


        function val = eof(obj)

            arguments (Output)
                val
            end


            val = ( obj.Index == obj.Length );

        end


        function str = getl(obj)

            arguments (Output)
                str
            end


            str = obj.gets;
            if ~isempty(str) && ~strcmpi(obj.Newline, 'NAN')
                str = str(1:end-numel(obj.Newline));
            end

        end


        function str = gets(obj)

            arguments (Output)
                str
            end


            str = char.empty();
            index = obj.Index;

            if isempty(obj.Newline)
                    obj.getNewlineCharacter();
            elseif strcmpi(obj.Newline, 'NAN')
                str = row(char(obj.Data(index+1:end)));
                return
            end

            while index < obj.Length
                nval = min(80, obj.Length-index);
                str = [str, row(char(obj.Data(index+1:index+nval)))]; %#ok<AGROW>
                index = index + nval;
                idx = strfind(str, obj.Newline);
                if ~isempty(idx)
                    str = str(1:idx(1)+numel(obj.Newline)-1);
                    break
                end
            end
            obj.Index = obj.Index + numel(str);

        end


        function [val, count] = read(obj, shape, precision)

            arguments (Input)
                obj
                shape     = [inf, 1]
                precision = 'int8=>int8'
            end

            arguments (Output)
                val
                count
            end


            index_prev = obj.Index;

            nvals = prod(shape, 'all');

            precisionC = tamara.char.split(lower(precision), '=>');
            typecast_type = precisionC{1};
            if numel(precisionC) > 1
                cast_type = precisionC{2};
            else
                cast_type = char.empty();
            end

            switch typecast_type
                case {'int8', 'uint8'}
                    % nvals = nvals

                case {'int16', 'uint16'}
                    nvals = ceil(nvals*2);

                case {'int32', 'uint32', 'single'}
                    nvals = ceil(nvals*4);

                case {'int64', 'uint64', 'double'}
                    nvals = ceil(nvals*8);

                otherwise
                    % do nothing => assume native
                    typecast_type = char.empty();

            end

            val = obj.Data(index_prev+1:min(index_prev+nvals, end));
            obj.Index = obj.Index + numel(val);
            if ~isempty(typecast_type)
                val = typecast(val, typecast_type);
            end
            if ~isempty(cast_type)
                val = cast(val, cast_type);
            end
            if ~iscolumn(shape)
                val = reshape(val, shape);
            end


            if nargout > 1
                count = numel(val);
            end

        end


        function rewind(obj)
            [~] = obj.seek(0, -1);
        end


        function val = seek(obj, offset, origin)

            arguments (Input)
                obj
                offset
                origin = 'bof'
            end

            arguments (Output)
                val double
            end

            val = 0;

            % validate "origin"
            if ischar(origin)
                switch lower(origin)
                    case 'bof'
                        origin = int8(-1);

                    case 'cof'
                        origin = int8(0);

                    case 'eof'
                        origin = int8(1);

                    otherwise
                        error('tamara:file:buffer:seek:argument:origin', '''origin'' must be a numeric scalar (-1, 0 or 1) or a char (''bof'', ''cof'' or ''eof''.')

                end

            elseif ~isnumeric(origin) || ~isscalar(origin) || ~any(origin == [-1, 0, 1])
                error('tamara:file:buffer:seek:argument:origin', '''origin'' must be a numeric scalar (-1, 0 or 1) or a char (''bof'', ''cof'' or ''eof''.')

            else
                origin = int8(origin);

            end

            switch origin
                case -1
                    new_index = 0 + offset;

                case 0
                    new_index = obj.Index + offset;

                case 1
                    new_index = obj.Length + offset;

            end

            if new_index > obj.Length
                new_index = obj.Length;
                val = -1;

            elseif new_index < 0
                new_index = 0;
                val = -1;

            end

            obj.Index = new_index;
        end


        function val = tell(obj)

            arguments (Output)
                val double
            end


            val = obj.Index;
        end
    end % end of methods


    methods (Hidden = true)
        function getNewlineCharacter(obj)

            idx = int64(1);
            while obj.Data(idx) ~= int8(10) && idx < obj.Length
                idx = idx + int64(1);
            end

            if isempty(idx)
                obj.Newline = 'NAN';
            elseif idx > 1 && obj.Data(idx-1) == 13
                obj.Newline = char([13, 10]);
            elseif obj.Data(idx+1) == 13
                obj.Newline = char([10, 13]);
            else
                obj.Newline = char(10);
            end

        end
    end % end of hidden methods

end


