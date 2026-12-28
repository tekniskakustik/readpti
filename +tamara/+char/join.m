


function y = join(str, delim)

if ~iscell(str)
    y = str;
    return

elseif isempty(str)
    y = char.empty();
    return

end

y = str{1};
for cellcount = 2:numel(str)
    y = [y, delim, str{cellcount}]; %#ok<AGROW>
end

end


