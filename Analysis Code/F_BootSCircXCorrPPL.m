function XrBoots = F_BootSCircXCorrPPL(XAve,YBootsAll1, YBootsAll2, YShuffAll1, YShuffAll2, ReTime)
% this function is used fot bootstrap XCorr
% it will compute the bootstrap and shuffle results at the same time
% it is always used to compare YBootsAll1 and YBootsAll2, will shift 2 and
% keep 1 stable
% I will also shuffle 2 and compare with non shuffle 1
% Created by Xuan, Aug 31, 2026
% I adjust this function from F_BootSCircXCorr, and this function is
% working on the circ_corsscorr on the papulation level
% so this time the YBootsAll1 is the ppl of observation avg of 1, and YBootsAll2
% is the ppl of the observation avg of 2
% Updated on Sep 9 2026:
% this time, YBootsAll per subject is [1000 * nX]. Instead of permutation
% from 13 subjects, I'm going to randomly do a draw from boostrap pool and
% shuffle pool from each subject and compute the circxcorr between the
% means. I will do it ReTime times. 

rng('shuffle')

lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
lagsX = [-fliplr(lagsX),0,lagsX];
rBoots = nan(ReTime, length(lagsX));
rShuff = nan(ReTime, length(lagsX));
SubjSize = height(YBootsAll1); % number of subject
for iTime = 1:ReTime
    % first sampling with replacement
    RandSubj = randi(SubjSize, 1, SubjSize);
    YBootsAll1i = YBootsAll1(RandSubj,:);
    YBootsAll2i = YBootsAll2(RandSubj,:);
    % get the avg of this random sampling
    YBootsAll1iAvg = mean(YBootsAll1i,'omitmissing');
    YBootsAll2iAvg = mean(YBootsAll2i,'omitmissing');
    XAve1 = XAve;
    nanCheck = isnan(YBootsAll1iAvg) | isnan(YBootsAll2iAvg);
    XAve1(nanCheck) = [];
    YBootsAll1iAvg(nanCheck) = [];
    YBootsAll2iAvg(nanCheck) = [];

    lagsX1 = cumsum(XAve1(2:end) - XAve1(1:end-1));
    lagsX1 = [-fliplr(lagsX1),0,lagsX1];
    mask = ismember(round(lagsX,5), round(lagsX1,5));

    [r, ~, ~] = circxcorr(YBootsAll1iAvg, YBootsAll2iAvg, length(XAve1)-1, 'fft');
    rBoots(iTime,mask) = r;

    %%%%% check the shuffle version
    YShuffAll1i = YShuffAll1(RandSubj,:);
    YShuffAll2i = YShuffAll2(RandSubj,:);
    % get the avg of this random sampling
    YShuffAll1iAvg = mean(YShuffAll1i,'omitmissing');
    YShuffAll2iAvg = mean(YShuffAll2i,'omitmissing');
    XAve1 = XAve;
    nanCheck = isnan(YShuffAll1iAvg) | isnan(YShuffAll2iAvg);
    XAve1(nanCheck) = [];
    YShuffAll1iAvg(nanCheck) = [];
    YShuffAll2iAvg(nanCheck) = [];

    lagsX1 = cumsum(XAve1(2:end) - XAve1(1:end-1));
    lagsX1 = [-fliplr(lagsX1),0,lagsX1];
    mask = ismember(round(lagsX,5), round(lagsX1,5));

    [r, ~, ~] = circxcorr(YShuffAll1iAvg, YShuffAll2iAvg, length(XAve1)-1, 'fft');
    rShuff(iTime,mask) = r;
end

rBootsAvg = mean(rBoots,'omitmissing');
rBootsLCI95 = prctile(rBoots, 2.5);
rBootsUCI95 = prctile(rBoots, 97.5);

rShuffAvg = mean(rShuff,'omitmissing');
rShuffLCI95 = prctile(rShuff, 2.5);
rShuffUCI95 = prctile(rShuff, 97.5);

rDiff = rBoots - rShuff;
rDiffLCI95 = prctile(rDiff, 2.5);
rDiffUCI95 = prctile(rDiff, 97.5);

XrBoots.lagsX = lagsX;

XrBoots.rBootsAvg = rBootsAvg;
XrBoots.rBootsLCI95 = rBootsLCI95;
XrBoots.rBootsUCI95 = rBootsUCI95;
XrBoots.rBootsLCI95Diff = rBootsAvg-rBootsLCI95;
XrBoots.rBootsUCI95Diff = rBootsUCI95-rBootsAvg;

XrBoots.rShuffAvg = rShuffAvg;
XrBoots.rShuffLCI95 = rShuffLCI95;
XrBoots.rShuffUCI95 = rShuffUCI95;
XrBoots.rShuffLCI95Diff = rShuffAvg-rShuffLCI95;
XrBoots.rShuffUCI95Diff = rShuffUCI95-rShuffAvg;

XrBoots.rDiff = rDiff;
XrBoots.rDiffLCI95 = rDiffLCI95;
XrBoots.rDiffUCI95 = rDiffUCI95;

end