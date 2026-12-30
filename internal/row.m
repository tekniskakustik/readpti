


function x = row(x)

if ~isrow(x) || ~isvector(x)
    x = x(:)';
end

end


