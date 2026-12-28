FFT_fMRI_analysis

## Align Nonmetric runs

For aligned averaging, Nonmetric runs starting with `block_nonmetric` receive
the same half-period phase shift as RhythmBlock runs starting with
`block_complex`. Runs starting with `block_simple` remain unshifted.
Unexpected Nonmetric start labels cause an error. Recalculate aligned maps
created before this correction.

The starting label is read from the header and first row of the events TSV;
empty trailing tab-separated fields do not affect it.

## Inspect subject maps

After setting up `opt` and its subject masks with `getMaskFile`, choose the
same subjects, smoothing, step and averaging method used to create the maps:

```matlab
opt.nStepsPerPeriod = 2;
opt.fftAvgMethod = 'time';
[subjectSummary, groupPeak] = inspectSubjectSNR(opt);
```

The table reports each subject's masked minimum, percentiles, maximum, peak
voxel (one-based SPM indices), and non-finite count. It also reports each
subject's value and mask membership at the group mean's peak. Histograms
show the central 1st-99th percentile; the table retains the extreme values.
The helper does not change the input maps.

## Threshold group FFT maps

`groupLevelzMapThreshold` reads the unscaled group mean and applies the
one-sided, uncorrected voxelwise p-value with the Gao 2018 `sqrt(n)` threshold
adjustment:

```matlab
opt.save.zmap = true;
groupLevelzMapThreshold(opt, 1e-3);  % exploratory, uncorrected
groupLevelzMapThreshold(opt, 1e-6);  % Gao-style, uncorrected
```

This adjustment is not a multiple-comparison correction or a random-effects
test. Interpreting the p-values requires independent, calibrated
subject-level null statistics; the spectral SNR values have not been shown to
satisfy that assumption. A threshold of `1e-6` does not automatically provide
Bonferroni correction for a different search space.
