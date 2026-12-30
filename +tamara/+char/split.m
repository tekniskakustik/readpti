


function [c, matches] = split(str, aDelim)

arguments (Input)
    str    char {mustBeCharScalarOrEmpty}
    aDelim char {mustBeCharScalar}
end

arguments (Output)
    c       cell
    matches cell
end

if any(strcmpi(aDelim, {'.', '\'}))
    aDelim = ['\', aDelim];
end

[c, matches] = regexp(str, aDelim, 'split', 'match');

end


