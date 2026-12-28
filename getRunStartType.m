function [startType, eventFile] = getRunStartType(boldFile)

    [boldPath, boldName] = fileparts(boldFile);
    runStem = regexp(boldName, ...
                     'sub-[^_]+_ses-[^_]+_task-[^_]+_run-[^_]+', ...
                     'match', 'once');
    if isempty(runStem)
        error('calculateSNR:invalidBoldName', ...
              'Could not identify the BIDS run name in %s.', boldFile);
    end

    eventFile = fullfile(boldPath, [runStem, '_events.tsv']);
    fid = fopen(eventFile, 'rt');
    if fid == -1
        error('calculateSNR:missingEventsFile', ...
              'Cannot open events file for BOLD run: %s', eventFile);
    end
    cleanup = onCleanup(@() fclose(fid));
    header = fgetl(fid);
    firstRow = fgetl(fid);
    if ~ischar(header) || ~ischar(firstRow)
        error('calculateSNR:invalidEventsFile', ...
              'Events file must contain a header and first row: %s', eventFile);
    end

    columns = strsplit(header, '\t', 'CollapseDelimiters', false);
    trialColumn = find(strcmp(strtrim(columns), 'trial_type'));
    values = strsplit(firstRow, '\t', 'CollapseDelimiters', false);
    if numel(trialColumn) ~= 1 || trialColumn > numel(values) || ...
            isempty(strtrim(values{trialColumn}))
        error('calculateSNR:invalidEventsFile', ...
              'Events file must contain a non-empty first trial_type: %s', eventFile);
    end
    startType = strtrim(values{trialColumn});

end
