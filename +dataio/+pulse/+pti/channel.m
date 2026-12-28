


classdef channel < matlab.mixin.SetGet & matlab.mixin.Copyable

    properties (Dependent = true)
        Name
    end

    properties
        Component        char    = char.empty()
        CorrectionFactor double  = 1
        Direction        char    = char.empty()
        Index            int32 % not in PTI file
        Offset           double  = 0
        OrgSignalName    char    = char.empty()
        OverloadRatio    double  = 0
        Point            uint32  = 0
        SampleFrequency  double
        SignalName       char    = char.empty()
        Unit             char    = char.empty()
        UseCorrection    logical = false
    end

    methods
        function val = get.Name(obj)
            strC = cell.empty();

            if ~isempty(obj.SignalName) && ~any(tamara.char.match_start(obj.SignalName, {'Signal', 'Channel'}, IgnoreCase = true))
                strC = {obj.SignalName};
            end

            if ~isempty(obj.Component)
                strC(end+1) = {obj.Component};
            end

            if ~isempty(obj.Point) && obj.Point ~= 0
                strC(end+1) = {sprintf('%.0f', obj.Point)};
            end
            
            if ~isempty(obj.Direction)
                switch lower(obj.Direction)
                    case 's'
                        % ignore

                    case {'-x', 'x-'}
                        strC(end+1) = {'X-'};

                    case {'+x', 'x+', 'x'}
                        strC(end+1) = {'X+'};

                    case {'-y', 'y-'}
                        strC(end+1) = {'Y-'};

                    case {'+y', 'y+', 'y'}
                        strC(end+1) = {'Y+'};

                    case {'-z', 'z-'}
                        strC(end+1) = {'Z-'};

                    case {'+z', 'z+', 'z'}
                        strC(end+1) = {'Z+'};

                end
            end
            if isempty(strC)
                if ~isempty(obj.SignalName)
                    strC = {obj.SignalName};
                else
                    strC = {obj.OrgSignalName};
                end
            end

            val = strtrim(tamara.char.join(strC, ':'));

            if isempty(val)
                val = 'NONE';
            end
        end

        function set.Component(obj, val)
            obj.Component = strtrim(val);
        end

        function set.Direction(obj, val)
            obj.Direction = strtrim(upper(val));
        end

        function set.OrgSignalName(obj, val)
            obj.OrgSignalName = strtrim(val);
        end

        function set.SignalName(obj, val)
            obj.SignalName = strtrim(val);
        end

        function set.Unit(obj, val)
            obj.Unit = strtrim(val);
        end
    end

end


