function groupLevelzMapThreshold(opt, pvalue)
    % Threshold the unadjusted group-mean FFT map using the Gao 2018
    % sqrt(n) assumption. pvalue is a one-sided, uncorrected voxelwise p.
    % This assumption requires independent, calibrated subject-level nulls
    % and does not correct for multiple comparisons.

    if isempty(opt.subjects)
        error('groupLevelzMapThreshold:noSubjects', 'opt.subjects must not be empty.');
    end
    if ~isnumeric(pvalue) || ~isscalar(pvalue) || ~isreal(pvalue) || ~isfinite(pvalue) || ...
            pvalue <= 0 || pvalue >= 0.5
        error('groupLevelzMapThreshold:invalidPvalue', ...
              'pvalue must be a scalar between 0 and 0.5.');
    end

    [fftDir, fftRootDir] = getFFTdir(opt, opt.subjects{1});
    [~, folder] = fileparts(fftDir);
    [~, avgTag] = getFftAvgMethod(opt);
    fileName = [opt.maskType, '_', avgTag, 'ZTarget_', getSubjectRangeTag(opt), '.nii'];
    fftFile = fullfile(fftRootDir, 'group', folder, fileName);
    if exist(fftFile, 'file') ~= 2
        error('groupLevelzMapThreshold:missingGroupMap', ...
              'Group FFT map not found: %s', fftFile);
    end

    threshold = sqrt(2) * erfcinv(2 * pvalue) / sqrt(numel(opt.subjects));
    fprintf(['FFT group mean: one-sided uncorrected p = %.8g, ', ...
             'threshold = %.6g (sqrt(n) assumption; n = %d).\n'], ...
            pvalue, threshold, numel(opt.subjects));
    fprintf('This threshold does not correct for multiple comparisons.\n');

    zHdr = spm_vol(fftFile);
    zImg = spm_read_vols(zHdr);
    if any(~isfinite(zImg(:)))
        error('groupLevelzMapThreshold:nonfiniteMap', ...
              'Group FFT map contains non-finite values: %s', fftFile);
    end
    zImg(zImg <= threshold) = 0;

    if opt.save.zmap
        [~, name] = fileparts(fftFile);
        pLabel = strrep(sprintf('%.8g', pvalue), '.', 'p');
        zHdr.fname = fullfile(fileparts(fftFile), ...
                              [name, '_thres-sqrtN-uncorrected-p', pLabel, '.nii']);
        spm_write_vol(zHdr, zImg);
        fprintf('Saved: %s\n', zHdr.fname);
    end
end
