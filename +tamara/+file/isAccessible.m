


function y = isAccessible(filepath)

arguments (Input)
    filepath char {mustBeFile}
end

arguments (Output)
    y int8
end

close_fileobj = false;
try
    fileobj = java.io.FileInputStream(filepath);
    close_fileobj = true;
    [~] = fileobj.read(1); % read one byte from file
    y = 1;
catch err
    if isa(err.ExceptionObject, 'java.io.IOException') && contains(err.message, 'cloud file provider')
        y = -1;
    else
        y = 0;
    end
end
if close_fileobj
    fileobj.close();
end

end


