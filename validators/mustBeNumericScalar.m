


function mustBeNumericScalar(A)

if ~isscalar(A) || ~isnumeric(A)
    throwAsCaller(MException('validators:mustBeNumericScalar', 'Value must be a numeric scalar.'));
end

end


