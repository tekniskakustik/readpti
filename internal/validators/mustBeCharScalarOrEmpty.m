


function mustBeCharScalarOrEmpty(text)

if ~ischar(text) || ~isempty(text) && ~isrow(text)
    throwAsCaller(MException('validators:mustBeCharScalar', 'Value must be a non-empty char vector.'));
end

end


