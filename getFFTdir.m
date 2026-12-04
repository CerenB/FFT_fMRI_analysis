% (C) Copyright 2020 RnB FFT-analysis developers

function [fftDir, mainDir] = getFFTdir(opt, subLabel)
    % sets a destination directory for FFT analysis results

    maskType = 'func';

    % output folder is <opt.fftProjectName>_derivatives_rnb_fft, e.g.
    % rhythmBlock, rhythmFT, nonmetric; plain 'rnb_fft' if not set
    if isfield(opt, 'fftProjectName') && ~isempty(opt.fftProjectName)
        mainDirName = [opt.fftProjectName, '_derivatives_rnb_fft'];
    else
        mainDirName = 'rnb_fft';
    end

    mainDir = fullfile(opt.derivativesDir, '..', mainDirName);

    % in the future omit hardcoding of subject - loop through instead
    subject = ['sub-', subLabel];
    session = 'ses-001';
    fftDirName = ['space-', opt.space, ...
                     '_FWHM-', num2str(opt.FWHM), ...
                     '_mask-', maskType, ...
                     '_step-', num2str(opt.nStepsPerPeriod)];

    % output the results
    fftDir =  fullfile(mainDir, subject, session, fftDirName);

    % create subject folder witn subfolders if doesn't exist

    if ~exist(fftDir, 'dir')

        dirsToMake = {subject, session, fftDirName};

        for idir = 1:length(dirsToMake)

            Thisdir = fullfile(mainDir, dirsToMake{1:idir});

            if ~exist(Thisdir)
                mkdir(Thisdir);
            end

        end

    end

end
