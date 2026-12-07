% (C) Copyright 2020 RnB FFT-analysis developers

function [method, tag] = getFftAvgMethod(opt)
    % How to average runs in the FFT analysis.
    %
    % 'time'      : average run time courses, then FFT (RhythmFT, PitchFT; all
    %               runs start with the same category).
    % 'magnitude' : FFT each run, then average magnitude spectra (RhythmBlock,
    %               Nonmetric; runs can start with either category).
    % 'aligned'   : FFT each run, align phases by run-start type (complex/simple),
    %               then average complex spectra. For RhythmBlock step 4 only.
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
        case 'aligned'
            tag = 'AlignAvg';
        otherwise
            error('getFftAvgMethod:invalidMethod', ...
                  'opt.fftAvgMethod must be ''time'', ''magnitude'', or ''aligned'', got ''%s''.', ...
                  method);
    end

end
