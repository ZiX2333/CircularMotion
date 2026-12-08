YfitStatAll = cell(1,SubjSize); Y1fitStatSfAll = cell(1,SubjSize);
phiStatAll = cell(1,SubjSize); phiStatSfAll = cell(1,SubjSize);
dcStatAll = cell(1,SubjSize); dcStatSfAll = cell(1,SubjSize);
ampStatAll = cell(1,SubjSize); ampStatSfAll = cell(1,SubjSize);
rmseStatAll = cell(1,SubjSize); rmseStatSfAll = cell(1,SubjSize);
r2StatAll = cell(1,SubjSize); r2StatSfAll = cell(1,SubjSize);

for iSubj = 1:SubjSize
    % %---- plot the statistic section define the statistic
    phiAvgAll = nan(6,1); dcAvgAll = phiAvgAll;ampAvgAll = phiAvgAll;rmseAvgAll = phiAvgAll;r2AvgAll = phiAvgAll;
    phiLCI95All = phiAvgAll; dcLCI95All = phiAvgAll; ampLCI95All = phiAvgAll; rmseLCI95All = phiAvgAll; r2LCI95All = phiAvgAll;
    phiUCI95All = phiAvgAll; dcUCI95All = phiAvgAll; ampUCI95All = phiAvgAll; rmseUCI95All = phiAvgAll; r2UCI95All = phiAvgAll;
    phiLCI95AvgAll = phiAvgAll; dcLCI95AvgAll = phiAvgAll; ampLCI95AvgAll = phiAvgAll; rmseLCI95AvgAll = phiAvgAll; r2LCI95AvgAll = phiAvgAll;
    phiUCI95AvgAll = phiAvgAll; dcUCI95AvgAll = phiAvgAll; ampUCI95AvgAll = phiAvgAll; rmseUCI95AvgAll = phiAvgAll; r2UCI95AvgAll = phiAvgAll;
    YfitAvgAll = nan(6,length(XAve)); YfitLCI95All = YfitAvgAll; YfitUCI95All = YfitAvgAll; YfitLCI95AveAll = YfitAvgAll; YfitUCI95AveAll = YfitAvgAll;

    phiSfAvgAll = nan(6,1); dcSfAvgAll = phiSfAvgAll;ampSfAvgAll = phiSfAvgAll;rmseSfAvgAll = phiSfAvgAll;r2SfAvgAll = phiSfAvgAll;
    phiSfLCI95All = phiSfAvgAll; dcSfLCI95All = phiSfAvgAll; ampSfLCI95All = phiSfAvgAll; rmseSfLCI95All = phiSfAvgAll; r2SfLCI95All = phiSfAvgAll;
    phiSfUCI95All = phiSfAvgAll; dcSfUCI95All = phiSfAvgAll; ampSfUCI95All = phiSfAvgAll; rmseSfUCI95All = phiSfAvgAll; r2SfUCI95All = phiSfAvgAll;
    phiSfLCI95AvgAll = phiSfAvgAll; dcSfLCI95AvgAll = phiSfAvgAll; ampSfLCI95AvgAll = phiSfAvgAll; rmseSfLCI95AvgAll = phiSfAvgAll; r2SfLCI95AvgAll = phiSfAvgAll;
    phiSfUCI95AvgAll = phiSfAvgAll; dcSfUCI95AvgAll = phiSfAvgAll; ampSfUCI95AvgAll = phiSfAvgAll; rmseSfUCI95AvgAll = phiSfAvgAll; r2SfUCI95AvgAll = phiSfAvgAll;
    Y1fitSfAvgAll = nan(6,length(XAve)); Y1fitSfLCI95All = Y1fitSfAvgAll; Y1fitSfUCI95All = Y1fitSfAvgAll; Y1fitSfLCI95AveAll = Y1fitSfAvgAll; Y1fitSfUCI95AveAll = Y1fitSfAvgAll;
    
    for iComp = 1:length(CGrp)
        phi = wrapToPi(phiAllAll{iSubj}{iComp}); dc = dcAllAll{iSubj}{iComp}; amp = ampAllAll{iSubj}{iComp};
        rmse = rmseAllAll{iSubj}{iComp}; r2 = r2AllAll{iSubj}{iComp}; Yfit = YfitAllAll{iSubj}{iComp};
        phiSf = phiAllSfAll{iSubj}{iComp}; dcSf = dcAllSfAll{iSubj}{iComp}; ampSf = ampAllSfAll{iSubj}{iComp};
        rmseSf = rmseAllSfAll{iSubj}{iComp}; r2Sf = r2AllSfAll{iSubj}{iComp}; Y1fitSf = Y1fitAllSfAll{iSubj}{iComp};

        % plot each parameters
        % phi = nan(1,ReTime); dc = phi; amp = phi; rmse = phi; r2 = phi;
        % Yfit = nan(size(SampY{iCond}));
        % avg define
        phiAvg = circ_mean_nan(phi'); dcAvg = mean(dc,'omitmissing'); ampAvg = mean(amp,'omitmissing');
        rmseAvg = mean(rmse,'omitmissing'); r2Avg = mean(r2,'omitmissing');
        phiAvgAll(iComp) = phiAvg; dcAvgAll(iComp) = dcAvg; ampAvgAll(iComp) = ampAvg;
        rmseAvgAll(iComp) = rmseAvg; r2AvgAll(iComp) = r2Avg;
        % lower 95%
        phiLCI95 = prctile(phi, 2.5); dcLCI95 = prctile(dc, 2.5); ampLCI95 = prctile(amp, 2.5);
        rmseLCI95 = prctile(rmse, 2.5); r2LCI95 = prctile(r2, 2.5);
        phiLCI95All(iComp) = phiLCI95; dcLCI95All(iComp) = dcLCI95; ampLCI95All(iComp) = ampLCI95;
        rmseLCI95All(iComp) = rmseLCI95; r2LCI95All(iComp) = r2LCI95;
        % upper 95%
        phiUCI95 = prctile(phi, 97.5); dcUCI95 = prctile(dc, 97.5); ampUCI95 = prctile(amp, 97.5);
        rmseUCI95 = prctile(rmse, 97.5); r2UCI95 = prctile(r2, 97.5);
        phiUCI95All(iComp) = phiUCI95; dcUCI95All(iComp) = dcUCI95; ampUCI95All(iComp) = ampUCI95;
        rmseUCI95All(iComp) = rmseUCI95; r2UCI95All(iComp) = r2UCI95;
        % lower 95 to mean
        phiLCI95Avg = phiAvg - phiLCI95; dcLCI95Avg = dcAvg - dcLCI95; ampLCI95Avg = ampAvg - ampLCI95;
        rmseLCI95Avg = rmseAvg - rmseLCI95; r2LCI95Avg = r2Avg - r2LCI95;
        phiLCI95AvgAll(iComp) = phiLCI95Avg; dcLCI95AvgAll(iComp) = dcLCI95Avg; ampLCI95AvgAll(iComp) = ampLCI95Avg;
        rmseLCI95AvgAll(iComp) = rmseLCI95Avg; r2LCI95AvgAll(iComp) = r2LCI95Avg;
        % upper 95 to mean
        phiUCI95Avg = phiUCI95 - phiAvg; dcUCI95Avg = dcUCI95 - dcAvg; ampUCI95Avg = ampUCI95 - ampAvg;
        rmseUCI95Avg = rmseUCI95 - rmseAvg; r2UCI95Avg = r2UCI95 - r2Avg;
        phiUCI95AvgAll(iComp) = phiUCI95Avg; dcUCI95AvgAll(iComp) = dcUCI95Avg; ampUCI95AvgAll(iComp) = ampUCI95Avg;
        rmseUCI95AvgAll(iComp) = rmseUCI95Avg; r2UCI95AvgAll(iComp) = r2UCI95Avg;

        YfitAvg = mean(Yfit,'omitmissing'); YfitAvgAll(iComp,:) = YfitAvg;
        YfitLCI95 = prctile(Yfit, 2.5); YfitLCI95All(iComp,:) = YfitLCI95;
        YfitUCI95 = prctile(Yfit, 97.5); YfitUCI95All(iComp,:) = YfitUCI95;
        YfitLCI95Ave = YfitAvg - YfitLCI95; YfitLCI95AveAll(iComp,:) = YfitLCI95Ave;
        YfitUCI95Ave = YfitUCI95 - YfitAvg; YfitUCI95AveAll(iComp,:) = YfitUCI95Ave;

        % for shuffle
        phiSfAvg = circ_mean_nan(phiSf'); dcSfAvg = mean(dcSf,'omitmissing'); ampSfAvg = mean(ampSf,'omitmissing');
        rmseSfAvg = mean(rmseSf,'omitmissing'); r2SfAvg = mean(r2Sf,'omitmissing');
        phiSfAvgAll(iComp) = phiSfAvg; dcSfAvgAll(iComp) = dcSfAvg; ampSfAvgAll(iComp) = ampSfAvg;
        rmseSfAvgAll(iComp) = rmseSfAvg; r2SfAvgAll(iComp) = r2SfAvg;
        % lower 95%
        phiSfLCI95 = prctile(phiSf, 2.5); dcSfLCI95 = prctile(dcSf, 2.5); ampSfLCI95 = prctile(ampSf, 2.5);
        rmseSfLCI95 = prctile(rmseSf, 2.5); r2SfLCI95 = prctile(r2Sf, 2.5);
        phiSfLCI95All(iComp) = phiSfLCI95; dcSfLCI95All(iComp) = dcSfLCI95; ampSfLCI95All(iComp) = ampSfLCI95;
        rmseSfLCI95All(iComp) = rmseSfLCI95; r2SfLCI95All(iComp) = r2SfLCI95;
        % upper 95%
        phiSfUCI95 = prctile(phiSf, 97.5); dcSfUCI95 = prctile(dcSf, 97.5); ampSfUCI95 = prctile(ampSf, 97.5);
        rmseSfUCI95 = prctile(rmseSf, 97.5); r2SfUCI95 = prctile(r2Sf, 97.5);
        phiSfUCI95All(iComp) = phiSfUCI95; dcSfUCI95All(iComp) = dcSfUCI95; ampSfUCI95All(iComp) = ampSfUCI95;
        rmseSfUCI95All(iComp) = rmseSfUCI95; r2SfUCI95All(iComp) = r2SfUCI95;
        % lower 95 to mean
        phiSfLCI95Avg = phiSfAvg - phiSfLCI95; dcSfLCI95Avg = dcSfAvg - dcSfLCI95; ampSfLCI95Avg = ampSfAvg - ampSfLCI95;
        rmseSfLCI95Avg = rmseSfAvg - rmseSfLCI95; r2SfLCI95Avg = r2SfAvg - r2SfLCI95;
        phiSfLCI95AvgAll(iComp) = phiSfLCI95Avg; dcSfLCI95AvgAll(iComp) = dcSfLCI95Avg; ampSfLCI95AvgAll(iComp) = ampSfLCI95Avg;
        rmseSfLCI95AvgAll(iComp) = rmseSfLCI95Avg; r2SfLCI95AvgAll(iComp) = r2SfLCI95Avg;
        % upper 95 to mean
        phiSfUCI95Avg = phiSfUCI95 - phiSfAvg; dcSfUCI95Avg = dcSfUCI95 - dcSfAvg; ampSfUCI95Avg = ampSfUCI95 - ampSfAvg;
        rmseSfUCI95Avg = rmseSfUCI95 - rmseSfAvg; r2SfUCI95Avg = r2SfUCI95 - r2SfAvg;
        phiSfUCI95AvgAll(iComp) = phiSfUCI95Avg; dcSfUCI95AvgAll(iComp) = dcSfUCI95Avg; ampSfUCI95AvgAll(iComp) = ampSfUCI95Avg;
        rmseSfUCI95AvgAll(iComp) = rmseSfUCI95Avg; r2SfUCI95AvgAll(iComp) = r2SfUCI95Avg;

        Y1fitSfAvg = mean(Y1fitSf,'omitmissing'); Y1fitSfAvgAll(iComp,:) = Y1fitSfAvg;
        Y1fitSfLCI95 = prctile(Y1fitSf, 2.5); Y1fitSfLCI95All(iComp,:) = Y1fitSfLCI95;
        Y1fitSfUCI95 = prctile(Y1fitSf, 97.5); Y1fitSfUCI95All(iComp,:) = Y1fitSfUCI95;
        Y1fitSfLCI95Ave = Y1fitSfAvg - Y1fitSfLCI95; Y1fitSfLCI95AveAll(iComp,:) = Y1fitSfLCI95Ave;
        Y1fitSfUCI95Ave = Y1fitSfUCI95 - Y1fitSfAvg; Y1fitSfUCI95AveAll(iComp,:) = Y1fitSfUCI95Ave;

    end
    YfitStatAll{iSubj} = {YfitAvgAll,YfitLCI95All,YfitUCI95All,YfitLCI95AveAll,YfitUCI95AveAll};
    Y1fitStatSfAll{iSubj} = {Y1fitSfAvgAll,Y1fitSfLCI95All,Y1fitSfUCI95All,Y1fitSfLCI95AveAll,Y1fitSfUCI95AveAll};
    phiStatAll{iSubj} = {phiAvgAll,phiLCI95All,phiUCI95All,phiLCI95AvgAll,phiUCI95AvgAll};
    phiStatSfAll{iSubj} = {phiSfAvgAll,phiSfLCI95All,phiSfUCI95All,phiSfLCI95AvgAll,phiSfUCI95AvgAll};
    dcStatAll{iSubj} = {dcAvgAll,dcLCI95All,dcUCI95All,dcLCI95AvgAll,dcUCI95AvgAll};
    dcStatSfAll{iSubj} = {dcSfAvgAll,dcSfLCI95All,dcSfUCI95All,dcSfLCI95AvgAll,dcSfUCI95AvgAll};
    ampStatAll{iSubj} = {ampAvgAll,ampLCI95All,ampUCI95All,ampLCI95AvgAll,ampUCI95AvgAll};
    ampStatSfAll{iSubj} = {ampSfAvgAll,ampSfLCI95All,ampSfUCI95All,ampSfLCI95AvgAll,ampSfUCI95AvgAll};
    rmseStatAll{iSubj} = {rmseAvgAll,rmseLCI95All,rmseUCI95All,rmseLCI95AvgAll,rmseUCI95AvgAll};
    rmseStatSfAll{iSubj} = {rmseSfAvgAll,rmseSfLCI95All,rmseSfUCI95All,rmseSfLCI95AvgAll,rmseSfUCI95AvgAll};
    r2StatAll{iSubj} = {r2AvgAll,r2LCI95All,r2UCI95All,r2LCI95AvgAll,r2UCI95AvgAll};
    r2StatSfAll{iSubj} = {r2SfAvgAll,r2SfLCI95All,r2SfUCI95All,r2SfLCI95AvgAll,r2SfUCI95AvgAll};

end