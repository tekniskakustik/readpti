


function waitfor(F, timeout)

arguments (Input)
    F       parallel.FevalFuture
    timeout double               {mustBeNumericScalar} = 60 % timeout in seconds
end

t = tic();

while any(strcmpi(F.State, {'queued', 'running'})) && toc(t) < timeout
    pause(0.05)
end

end


