function testRunAlignment()
  n = 104;
  spectrum = ones(n, 2);
  nonmetric = alignFftRun(spectrum, 'block_nonmetric', 'Nonmetric', 'events.tsv');
  complex = alignFftRun(spectrum, 'block_complex', 'RhythmBlock', 'events.tsv');
  assert(max(abs(nonmetric(:) - complex(:))) < 1e-12);
  assert(abs(nonmetric(6, 1) + 1) < 1e-12);
  assert(isequal(alignFftRun(spectrum, 'block_simple', 'Nonmetric', ...
                             'events.tsv'), spectrum));
  try
    alignFftRun(spectrum, 'unknown', 'Nonmetric', 'events.tsv');
    error('testRunAlignment:expectedError', 'Unexpected start type was accepted.');
  catch exception
    assert(strcmp(exception.identifier, 'calculateSNR:invalidRunStartType'));
  end

  testDir = tempname;
  mkdir(testDir);
  eventFile = fullfile(testDir, 'sub-024_ses-001_task-Nonmetric_run-001_events.tsv');
  cleanup = onCleanup(@() removeFixture(eventFile, testDir));
  fid = fopen(eventFile, 'wt');
  fprintf(fid, 'onset\tduration\ttrial_type\t\t\n0\t1\tblock_nonmetric\t\t\n');
  fclose(fid);
  boldFile = fullfile(testDir, 's6sub-024_ses-001_task-Nonmetric_run-001_bold.nii');
  [startType, actualFile] = getRunStartType(boldFile);
  assert(strcmp(startType, 'block_nonmetric'));
  assert(strcmp(actualFile, eventFile));

  fid = fopen(eventFile, 'wt');
  fprintf(fid, 'onset\ttrial_type\tother\n0\t\tvalue\n');
  fclose(fid);
  try
    getRunStartType(boldFile);
    error('testRunAlignment:expectedError', 'Empty trial type was accepted.');
  catch exception
    assert(strcmp(exception.identifier, 'calculateSNR:invalidEventsFile'));
  end
end

function removeFixture(eventFile, testDir)
  if exist(eventFile, 'file')
    delete(eventFile);
  end
  rmdir(testDir);
end
