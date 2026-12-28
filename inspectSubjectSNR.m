function [subjectSummary, groupPeak] = inspectSubjectSNR(opt)
    % Inspect saved subject FFT maps within their masks without modifying them.
    % Set subjects, maskFile, maskType, FWHM, nStepsPerPeriod and fftAvgMethod
    % as for groupAverageSNR. Voxel coordinates use SPM's one-based indexing.

    nSubjects = numel(opt.subjects);
    if nSubjects == 0
        error('inspectSubjectSNR:noSubjects', 'opt.subjects must not be empty.');
    end
    if ~isfield(opt, 'maskFile') || size(opt.maskFile, 1) ~= nSubjects || ...
            size(opt.maskFile, 2) ~= 1
        error('inspectSubjectSNR:invalidMasks', ...
              'opt.maskFile must contain one mask per subject in opt.subjects.');
    end

    [~, avgTag] = getFftAvgMethod(opt);
    minValue = nan(nSubjects, 1);
    p01 = nan(nSubjects, 1);
    medianValue = nan(nSubjects, 1);
    p99 = nan(nSubjects, 1);
    maxValue = nan(nSubjects, 1);
    maxVoxel = nan(nSubjects, 3);
    nonfiniteCount = zeros(nSubjects, 1);
    values = cell(nSubjects, 1);
    images = [];
    masks = [];

    for iSub = 1:nSubjects
        subLabel = opt.subjects{iSub};
        inputDir = getFFTdir(opt, subLabel);
        subOpt = getSpecificBoldFiles(opt, subLabel);
        if isempty(subOpt.allFiles)
            error('inspectSubjectSNR:noBoldFiles', 'No BOLD files found for sub-%s.', subLabel);
        end
        [~, boldFileName] = fileparts(subOpt.allFiles{1});
        boldFileName = regexprep(boldFileName, 'run-(\d*)_', '');
        fileName = [opt.maskType, '_', avgTag, 'ZTarget_', boldFileName, '.nii'];
        mapFile = fullfile(inputDir, fileName);
        if exist(mapFile, 'file') ~= 2
            error('inspectSubjectSNR:missingMap', 'Subject FFT map not found: %s', mapFile);
        end
        if exist(opt.maskFile{iSub}, 'file') ~= 2
            error('inspectSubjectSNR:missingMask', ...
                  'Subject mask not found: %s', opt.maskFile{iSub});
        end

        hdr = spm_vol(mapFile);
        maskHdr = spm_vol(opt.maskFile{iSub});
        if iSub == 1
            referenceHdr = hdr;
        end
        [compatible, reason] = spm_check_orientations([referenceHdr, hdr, maskHdr], false);
        if ~compatible
            error('inspectSubjectSNR:incompatibleImages', 'sub-%s: %s', subLabel, reason);
        end
        img = spm_read_vols(hdr);
        mask = spm_read_vols(maskHdr) > 0;
        valid = mask & isfinite(img);
        nonfiniteCount(iSub) = sum(mask(:) & ~isfinite(img(:)));
        values{iSub} = img(valid);
        if isempty(values{iSub})
            error('inspectSubjectSNR:noFiniteVoxels', ...
                  'No finite values inside the mask for sub-%s.', subLabel);
        end

        minValue(iSub) = min(values{iSub});
        percentiles = prctile(values{iSub}, [1, 50, 99]);
        p01(iSub) = percentiles(1);
        medianValue(iSub) = percentiles(2);
        p99(iSub) = percentiles(3);
        [maxValue(iSub), localIndex] = max(values{iSub});
        validIndices = find(valid);
        [maxVoxel(iSub, 1), maxVoxel(iSub, 2), maxVoxel(iSub, 3)] = ...
            ind2sub(size(img), validIndices(localIndex));

        images = cat(4, images, img);
        masks = cat(4, masks, mask);
    end

    subjectSummary = table(opt.subjects(:), minValue, p01, medianValue, p99, ...
                           maxValue, maxVoxel(:, 1), maxVoxel(:, 2), maxVoxel(:, 3), ...
                           nonfiniteCount, ...
                           'VariableNames', {'Subject', 'Min', 'P01', 'Median', 'P99', ...
                                             'Max', 'MaxI', 'MaxJ', 'MaxK', 'Nonfinite'});

    groupPeak = [];
    meanImg = mean(images, 4);
    if any(~isfinite(meanImg(:)))
        warning('inspectSubjectSNR:nonfiniteGroup', ...
                'Group peak omitted: at least one group-mean voxel is not finite.');
    else
        [peakValue, peakIndex] = max(meanImg(:));
        [i, j, k] = ind2sub(size(meanImg), peakIndex);
        world = referenceHdr.mat * [i; j; k; 1];
        peakValues = reshape(images, [], nSubjects);
        peakMasks = reshape(masks, [], nSubjects);
        subjectSummary.GroupPeakValue = peakValues(peakIndex, :)';
        subjectSummary.GroupPeakInMask = peakMasks(peakIndex, :)';
        groupPeak.voxel = [i, j, k];
        groupPeak.worldMM = world(1:3)';
        groupPeak.mean = peakValue;
        groupPeak.scaledMean = peakValue * sqrt(nSubjects);
        fprintf('Group peak: voxel [%d %d %d], world [%.2f %.2f %.2f] mm.\n', ...
                i, j, k, world(1), world(2), world(3));
        fprintf('Mean = %.6g; mean * sqrt(%d) = %.6g.\n', ...
                peakValue, nSubjects, groupPeak.scaledMean);
    end
    disp(subjectSummary);

    figure('Name', ['Subject FFT distributions: ', avgTag], 'NumberTitle', 'off');
    nCols = ceil(sqrt(nSubjects));
    nRows = ceil(nSubjects / nCols);
    for iSub = 1:nSubjects
        subplot(nRows, nCols, iSub);
        centralValues = values{iSub}(values{iSub} >= p01(iSub) & ...
                                     values{iSub} <= p99(iSub));
        histogram(centralValues, 50);
        title(['sub-', opt.subjects{iSub}]);
        xlabel('Spectral SNR (1st-99th percentile)');
        ylabel('Voxels');
    end
end
