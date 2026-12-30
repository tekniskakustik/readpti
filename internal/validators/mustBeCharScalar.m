


function mustBeCharScalar(text)

if ~ischar(text) || ~isrow(text) || isempty(text)
    throwAsCaller(MException('validators:mustBeCharScalar', 'Value must be a non-empty char vector.'));
end

end


