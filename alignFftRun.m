function runFT = alignFftRun(runFT, startType, taskName, eventFile)

    if strcmpi(taskName, 'Nonmetric')
        if ~ismember(startType, {'block_simple', 'block_nonmetric'})
            error('calculateSNR:invalidRunStartType', ...
                  'Unexpected Nonmetric start type "%s" in %s.', startType, eventFile);
        end
        shiftRun = strcmp(startType, 'block_nonmetric');
    else
        shiftRun = strcmp(startType, 'block_complex');
    end

    if shiftRun
        % Half the step-4 period is one-tenth of the full run.
        n = size(runFT, 1);
        k = (0:n-1)';
        k(k > n/2) = k(k > n/2) - n;
        runFT = runFT .* exp(-1i * 2*pi * k * (n/10) / n);
    end

end
