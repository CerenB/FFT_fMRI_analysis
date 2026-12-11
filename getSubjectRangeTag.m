% (C) Copyright 2020 RnB FFT-analysis developers

function tag = getSubjectRangeTag(opt)
    % tag for group output names: first and last subject in opt.subjects
    % and the number of subjects, e.g. 'subjects024-033_subNb-10'

    subjects = opt.subjects;

    tag = ['subjects', subjects{1}, '-', subjects{end}, ...
           '_subNb-', num2str(numel(subjects))];

end
