% (C) Copyright 2020 RnB FFT-analysis developers

function [method, tag] = getFftAvgMethod(opt)
    % How to average runs in the FFT analysis.
    %
    % 'time'      : average run time courses, then FFT (RhythmFT, PitchFT; all
    %               runs start with the same category).
    % 'magnitude' : FFT each run, then average magnitude spectra (RhythmBlock,
    %               Nonmetric; runs can start with either category).
    %
    % Override with opt.fftAvgMethod. tag is used in output file names; 'time'
    % keeps the original 'Avg' names.

    if isfield(opt, 'fftAvgMethod') && ~isempty(opt.fftAvgMethod)
        method = lower(opt.fftAvgMethod);
    elseif any(strcmpi(opt.taskName, {'RhythmBlock', 'Nonmetric'}))
        method = 'magnitude';
    else
        method = 'time';
    end

    switch method
        case 'time'
            tag = 'Avg';
        case 'magnitude'
            tag = 'MagAvg';
        otherwise
            error('getFftAvgMethod:invalidMethod', ...
                  'opt.fftAvgMethod must be ''time'' or ''magnitude'', got ''%s''.', ...
                  method);
    end

end
