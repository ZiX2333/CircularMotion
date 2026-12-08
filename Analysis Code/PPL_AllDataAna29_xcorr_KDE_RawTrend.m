% Data Processing
% This script is used for data processing for all subject's data
% Created on Jun 19
%   Main use for ending error relevant analysis
% Adjusted on July 23 2024
%   Add the KL divergence cross subject analysis
% Adjusted on Aug 05 2024
%   Add the comparision
% Adjusted on Sep 12 2024
%   Plot the ending error in polar plot
% Adjusted on Sep 16
%   Plot the ending error in polar plot with eye axis
% Adjusted on Sep 18
%   Plot the polar plot of the RT
% Adjusted on Jan 02
%   Plot TMrk polar plot ending error, for -80ms
% Adjusted on Feb 19 2025
%   Plot the Target location at gocue as a function of RT
% Adjusted on Apr 24 2025
%   Polar plots for ending error as a function of eye location, for RT
% Adjusted on Jul 16 2025
%   Plot the sig bar of the averaged result for amp err
% Adjusted on Feb 05 2026
%   Plot the RT and Cur distribution
% Adjusted on Feb 19 2026
%   Plot the Amp err, ang err, RT, cur comparision
% Adjusted on Feb 25 2026
%   Plot the CCW compare to CW after destationary and centralized
% Adjusted on Mar 11 2026
%   Plot the Correlation between RT and Ang Err and Amp Err (RRE), linear first
%   then cross correlation..
%   Add the function plots for Bootstap method
% Adjusted on Aug 14 2026
%   Phase analysis for kernal density and Amp Error and amp err (not RRE)
%   I want to re-analysis this data using a new step
%   The step in this data set is 9 deg and 45 deg window, changing a new
%   step? winSize = pi/4; stepSize = pi/20;
% Adjusted on Aug 21 2026
%   I will change the step size and window size and see
%   also change the sinfit to close form sinfit
%   this only used to plot the Dir Err version
% Adjusted on Aug 25 2026
%   Similar ana as Aug 21 but focus on amplitude error
% Adjusted on Aug 26 2026
%   Do the analysis to see if stationary condition have a pattern or not
%   And all other original direction error and amplitude error
% Adjusted on Sep 23 2026
%   Do the same analysis for Curvature as a function of eye direction
% Adjusted on Sep 24 2026
%   Going to do the same analysis as sep 23 just change the x axis to
%   target direction
% Adjusted on Sep 24 2026
%   Analysis on sacc density, includes xcorr. needs to be careful about the
%   shuffle way

%% Basic info
LegText = [{'Stationary'},{'CCW 15'},{'CCW 30'},{'CCW 45'},{'CW 15'},{'CW 30'},{'CW 45'}];
% CondI = [0,1,3,5]; % CCW
% CondName = 'CCW';
% % CondI = [0,2,4,6];
% % CondName = 'CW';

% CondI = [0,1,3,5,2,4,6]; % CCW % CW
CondI = [1,2,3,4,5,6,7]; % Sta % CCW % CW
CondIComp = [1,2,3,4; 1,5,6,7]; % When I want to compare with stationary
CondICompName = {'CCW','CW'};
SpdName = [{'Sta'},{'15'},{'30'},{'45'}];
CondName = '_AllSubj';
CompGrpTt = {'30 to 15','45 to 15', '45 to 30'};

colorRGB = [0 0.4470 0.7410;... % blue
    0.9290 0.6940 0.1250;... %yellow
    0.4660 0.6740 0.1880;... % green;
    0.8500 0.3250 0.0980;...
    0.9290 0.6940 0.1250;... %yellow
    0.4660 0.6740 0.1880;... % green;
    0.8500 0.3250 0.0980];% orange
% light one
colorRGB1 = [202, 218, 237;...
    248, 222, 126;... % 246, 219, 117
    206, 232, 195;...
    246, 210, 168;...
    248, 222, 126;... % 246, 219, 117
    206, 232, 195;...
    246, 210, 168]/255;
% dark one
colorRGB2 = [72, 128, 184;... %blue
    206, 137, 56;... % yellow 238, 169, 60 194, 123, 55
    85, 161, 92;... % green),2)
    213, 95, 43;...
    206, 137, 56;... % yellow 238, 169, 60
    85, 161, 92;... % green),2)
    213, 95, 43]/255; %pink/orange

ifDoBasic = 1;
% SubjSize = length(DataAll1);
SubjSize = 13;
iFigAcc = 0;
SecNum = 0;

% -100, -80, -60, -40, -20, 0, Sacc Off
iTime = 1;
% remember to add the para for different variables
MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};
ylimRTOri = [50, 450]; ylimRTdeMean = [-200, 200]; ylimRTdeMeanCen = [-100, 100]; ylimRTdeMeanCenComp = [-200,100];
ylimCurOri = [-1, 1];
ylimAmpErrOri = [-5, 5]; ylimAmpErrdeMean = [-5, 5]; ylimAmpErrdeMeanCen = [-2,2]; ylimAmpErrdeMeanCenComp = [-4,2];
ylimDirErrOri = deg2rad([-50,50]); ylimAngErrdeMean = deg2rad([-50,50]);
ylimAngErrdeMeanCen = deg2rad([-30,30]); ylimAngErrdeMeanCenComp = deg2rad([-30,60]);

alpha = 0.05; % alpha = 0.05

% [c,lags] = xcorr(AmpErrAveY(I), AmpErrAveY(I), 'normalized');
%         stem(lagsX,c,'color',colorRGB(iCond,:))

% result direction:
% ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Aug17_26_AmpError_Phase_Fit/';
ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Sep24_26_Phase_Trend_EyeAxis/';

%% 0. Recalculate a fsigma that can better capture the data
% fSigmaAll = zeros(SubjSize,length(CondI));
% fSigmaAll1 = zeros(SubjSize,length(CondIComp(1,:)));
% 
% for iSubj = 1:SubjSize
%     sbd = DataAll1(iSubj).sbd;
%     for iCond = CondI
%         datas1 = find([sbd.TarDir] == iCond & ([sbd.TrialStatus] == 1 | [sbd.TrialStatus] == 5));
%         EyeEndTta = wrapToPi(sbd.SacEnd2E(3,datas1));
%         [fSigma, ~] = F_CircKDE_Sigma(EyeEndTta);
%         fSigmaAll(iSubj,iCond) = fSigma;
%     end
% end
% 
% for iSubj = 1:SubjSize
%     sbd = DataAll1(iSubj).sbd;
%     for iCond = CondIComp(1,:)
%         datas1 = find(([sbd.TarDir] == iCond | [sbd.TarDir] == CondIComp(2,iCond))...
%                 & ([sbd.TrialStatus] == 1 | [sbd.TrialStatus] == 5));
%         EyeEndTta = wrapToPi(sbd.SacEnd2EAngFlip(datas1));
%         [fSigma1, ~] = F_CircKDE_Sigma(EyeEndTta);
%         fSigmaAll1(iSubj,iCond) = fSigma1;
%     end
% end

% fSigmaAvg = mean(fSigmaAll(:));

%% 1. The Original KDE, no flipping the CW per velocity
StepSZ = deg2rad(2); % the size of step
fSigmaAvg = 0.3;
vfPDFSamples1 = 0:StepSZ:2*pi;
vfPDFSamples = vfPDFSamples1(1:end-1);
% eventually I'm going to remove the end number to avoid overlap
% [vfPDFSamplesWrap,I] = sort(mod(wrapTo2Pi(vfPDFSamples)-pi/2, pi*2));

for iSubj = 1:13
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);

    % create a table to save data
    numRows = 7; varNames = {'Condi','datas1','vfPDFSamples1','vfPDFSamples','vfPDFSamplesWrap',...
        'fSigma','EyeEndTtaWrap','vfEstimateEyeEnd','EyeEndKdeBoots','EyeEndKdeShuff'};
    varTypes = {'double','cell','cell','cell','cell','double','cell','cell','cell','cell'};
    % 30 means window size, 2 means step size
    KDEVelE = table('Size',[numRows,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);

    sbd = DataAll1(iSubj).sbd;
    t = tiledlayout('flow');

    % in CW, the direction error needs to flip to compare with CW
    for iCond = CondI
        nexttile
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile; % This creates the (2,1) tile
        end

        datas1 = find([sbd.TarDir] == iCond & ([sbd.TrialStatus] == 1 | [sbd.TrialStatus] == 5));

        % plot the xline and yline
        hold on
        xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1)
        yline(0,'k:','LineWidth', 1)

        EyeEndTta = wrapTo2Pi(sbd.SacEnd2EAngWrap(datas1));
        vfEstimateEyeEnd = circ_ksdensity(EyeEndTta, vfPDFSamples, [0, 2*pi], fSigmaAvg);

        %%%%% plot the bootstrap moving average %%%%%
        ReTime = 1000; SampS = length(EyeEndTta);
        EyeEndKdeBoots = F_BootSCartSlidWin_KDE(EyeEndTta,SampS,ReTime,fSigmaAvg,vfPDFSamples);
        % [YBootS, ~] = F_CartPlot_BootS_CircMean(XV,YV,ReTime,winSize,stepSize,winRange);
        % XAve = YBoots{iCond}.SampXAveAve;
        EyeEndKdeBootsAvg = EyeEndKdeBoots.SampVkdeAve;
        EyeEndKdeBootsAll = EyeEndKdeBoots.SampVkde;
        EyeEndKdeUCI95Boots = EyeEndKdeBoots.SampVkdeUCI95Ave;
        EyeEndKdeLCI95Boots = EyeEndKdeBoots.SampVkdeLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(vfPDFSamples,EyeEndKdeBootsAvg,[EyeEndKdeLCI95Boots;EyeEndKdeUCI95Boots]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.7,'EdgeColor','none')
        % overlay the original one just to see
        plot(vfPDFSamples, vfEstimateEyeEnd,'r--','LineWidth',0.5)

        %%%%% plot the Shuffle moving average
        EyeEndKdeShuff = F_ShuffTest_KDE(EyeEndTta,ReTime,fSigmaAvg,vfPDFSamples);
        EyeEndKdeShuffAvg = EyeEndKdeShuff.ShuffVkdeAve;
        EyeEndKdeShuffAll = EyeEndKdeShuff.ShuffVkde;
        EyeEndKdeUCI95Shuff = EyeEndKdeShuff.ShuffVkdeUCI95Ave;
        EyeEndKdeLCI95Shuff = EyeEndKdeShuff.ShuffVkdeLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl2,hp] = boundedline(vfPDFSamples,EyeEndKdeShuffAvg,[EyeEndKdeLCI95Shuff;EyeEndKdeUCI95Shuff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.5,'EdgeColor','none')

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        % xticklabels([0,90,180,270,360])
        xlim(deg2rad([-5,365]))

        ylim([0,0.5])

        title(LegText{iCond});
        if iCond == 1
            xlabel('Eye Direction at Sacc End')
            ylabel('KDE')
        end
        set(gca,'Fontsize',16)

        % save data for each condition
        KDEVelE.Condi(iCond) = iCond;
        KDEVelE.datas1(iCond) = {datas1};
        KDEVelE.vfPDFSamples1(iCond) = {vfPDFSamples1};
        KDEVelE.vfPDFSamples(iCond) = {vfPDFSamples};
        % KDEVelE.vfPDFSamplesWrap(iCond) = {vfPDFSamplesWrap};
        KDEVelE.fSigma(iCond) = fSigmaAvg;
        KDEVelE.EyeEndTtaWrap(iCond) = {EyeEndTta};
        KDEVelE.vfEstimateEyeEnd(iCond) = {vfEstimateEyeEnd};
        KDEVelE.EyeEndKdeBoots(iCond) = {EyeEndKdeBoots};
        KDEVelE.EyeEndKdeShuff(iCond) = {EyeEndKdeShuff};

    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.KDEVelE = KDEVelE;

    % % % save figure
    % savefig(gcf,[ResultDir,'EyeEndKDE_Vel_',PartInfo.Names{iSubj},'.fig']);
    % savebigPNG(gcf, [ResultDir,'EyeEndKDE_Vel_',PartInfo.Names{iSubj},'.png'])
    
end
close all


%% 1. The Original KDE, flipping the CW per velocity
StepSZ = deg2rad(2); % the size of step
fSigmaAvg = 0.3;
vfPDFSamples1 = 0:StepSZ:2*pi;
vfPDFSamples = vfPDFSamples1(1:end-1);
% eventually I'm going to remove the end number to avoid overlap

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);

    % create a table to save data
    numRows = 7; varNames = {'Condi','datas1','vfPDFSamples1','vfPDFSamples','fSigma','EyeEndTtaWrap','vfEstimateEyeEnd','EyeEndKdeBoots','EyeEndKdeShuff'};
    varTypes = {'double','cell','cell','cell','double','cell','cell','cell','cell'};
    KDEVelE_CWFlip = table('Size',[numRows,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);

    sbd = DataAll1(iSubj).sbd;
    t = tiledlayout('flow');

    % in CW, the direction error needs to flip to compare with CW
    for iCond = CondI
        nexttile
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile; % This creates the (2,1) tile
        end

        datas1 = find([sbd.TarDir] == iCond & ([sbd.TrialStatus] == 1 | [sbd.TrialStatus] == 5));

        % plot the xline and yline
        hold on
        xline(deg2rad([0,90,180,270,360]),'k-','LineWidth', 1)
        yline(0,'k-','LineWidth', 1)

        EyeEndTta = wrapTo2Pi(sbd.SacEnd2EAngWrapFlip(datas1));
        vfEstimateEyeEnd = circ_ksdensity(EyeEndTta, vfPDFSamples, [0, 2*pi], fSigmaAvg);

        %%%%% plot the bootstrap moving average %%%%%
        ReTime = 1000; SampS = length(EyeEndTta);
        EyeEndKdeBoots = F_BootSCartSlidWin_KDE(EyeEndTta,SampS,ReTime,fSigmaAvg,vfPDFSamples);
        % [YBootS, ~] = F_CartPlot_BootS_CircMean(XV,YV,ReTime,winSize,stepSize,winRange);
        % XAve = YBoots{iCond}.SampXAveAve;
        EyeEndKdeBootsAvg = EyeEndKdeBoots.SampVkdeAve;
        EyeEndKdeBootsAll = EyeEndKdeBoots.SampVkde;
        EyeEndKdeUCI95Boots = EyeEndKdeBoots.SampVkdeUCI95Ave;
        EyeEndKdeLCI95Boots = EyeEndKdeBoots.SampVkdeLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(vfPDFSamples,EyeEndKdeBootsAvg,[EyeEndKdeLCI95Boots;EyeEndKdeUCI95Boots]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.7,'EdgeColor','none')
        % overlay the original one just to see
        plot(vfPDFSamples, vfEstimateEyeEnd,'r--','LineWidth',0.5)

        %%%%% plot the Shuffle moving average
        EyeEndKdeShuff = F_ShuffTest_KDE(EyeEndTta,ReTime,fSigmaAvg,vfPDFSamples);
        EyeEndKdeShuffAvg = EyeEndKdeShuff.ShuffVkdeAve;
        EyeEndKdeShuffAll = EyeEndKdeShuff.ShuffVkde;
        EyeEndKdeUCI95Shuff = EyeEndKdeShuff.ShuffVkdeUCI95Ave;
        EyeEndKdeLCI95Shuff = EyeEndKdeShuff.ShuffVkdeLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl2,hp] = boundedline(vfPDFSamples,EyeEndKdeShuffAvg,[EyeEndKdeLCI95Shuff;EyeEndKdeUCI95Shuff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.5,'EdgeColor','none')

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim([0,0.5])

        title(LegText{iCond});
        if iCond == 1
            xlabel('Eye Direction at Sacc End')
            ylabel('KDE')
        end
        set(gca,'Fontsize',16)

        % save data for each condition
        KDEVelE_CWFlip.Condi(iCond) = iCond;
        KDEVelE_CWFlip.datas1(iCond) = {datas1};
        KDEVelE_CWFlip.vfPDFSamples1(iCond) = {vfPDFSamples1};
        KDEVelE_CWFlip.vfPDFSamples(iCond) = {vfPDFSamples};
        KDEVelE_CWFlip.fSigma(iCond) = fSigmaAvg;
        KDEVelE_CWFlip.EyeEndTtaWrap(iCond) = {EyeEndTta};
        KDEVelE_CWFlip.vfEstimateEyeEnd(iCond) = {vfEstimateEyeEnd};
        KDEVelE_CWFlip.EyeEndKdeBoots(iCond) = {EyeEndKdeBoots};
        KDEVelE_CWFlip.EyeEndKdeShuff(iCond) = {EyeEndKdeShuff};

    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.KDEVelE_CWFlip = KDEVelE_CWFlip;

    % % save figure
    % savefig(gcf,[ResultDir,'EyeEndKDE_Vel_CWFlip_',PartInfo.Names{iSubj},'.fig']);
    % savebigPNG(gcf, [ResultDir,'EyeEndKDE_Vel_CWFlip_',PartInfo.Names{iSubj},'.png'])
end
close all

%% 1.1. The Original KDE, sinewave and FT fit, per speed
StepSZ = deg2rad(2); % the size of step
fSigmaAvg = 0.3;
vfPDFSamples1 = 0:StepSZ:2*pi;
vfPDFSamples = vfPDFSamples1(1:end-1);

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,854,712]);

    % create a table to save data
    numRows = 4; varNames = {'Condi','datas1','vfPDFSamples1','vfPDFSamples','fSigma','EyeEndTtaWrap','vfEstimateEyeEnd','EyeEndKdeBoots','EyeEndKdeShuff'};
    varTypes = {'double','cell','cell','cell','double','cell','cell','cell','cell'};
    % 30 means window size, 2 means step size
    KDESpdE = table('Size',[numRows,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);
    
    sbd = DataAll1(iSubj).sbd;
    t = tiledlayout('flow');
    
        for iCond = CondIComp(1,:)
            nexttile
            % if iCond == 5
            %     set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            %     nexttile; % This creates the (2,1) tile
            % end
            % find both x and y
            datas1 = find(([sbd.TarDir] == iCond | [sbd.TarDir] == CondIComp(2,iCond))...
                & ([sbd.TrialStatus] == 1 | [sbd.TrialStatus] == 5));

            % plot the xline and yline
            hold on
            xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1)
            yline(0,'k:','LineWidth', 1)

            % take the x and y
            EyeEndTta = wrapTo2Pi(sbd.SacEnd2EAngWrapFlip(datas1));
            vfEstimateEyeEnd = circ_ksdensity(EyeEndTta, vfPDFSamples, [0, 2*pi], fSigmaAvg);

            %%%%% plot the bootstrap moving average %%%%%
            ReTime = 1000; SampS = length(EyeEndTta);
            EyeEndKdeBoots = F_BootSCartSlidWin_KDE(EyeEndTta,SampS,ReTime,fSigmaAvg,vfPDFSamples);
            % [YBootS, ~] = F_CartPlot_BootS_CircMean(XV,YV,ReTime,winSize,stepSize,winRange);
            % XAve = YBoots{iCond}.SampXAveAve;
            EyeEndKdeBootsAvg = EyeEndKdeBoots.SampVkdeAve;
            EyeEndKdeBootsAll = EyeEndKdeBoots.SampVkde;
            EyeEndKdeUCI95Boots = EyeEndKdeBoots.SampVkdeUCI95Ave;
            EyeEndKdeLCI95Boots = EyeEndKdeBoots.SampVkdeLCI95Ave;

            % use boundedline to plot which can also skip the nan point
            [hl1,hp] = boundedline(vfPDFSamples,EyeEndKdeBootsAvg,[EyeEndKdeLCI95Boots;EyeEndKdeUCI95Boots]');
            set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
            set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.7,'EdgeColor','none')
            % overlay the original one just to see
            plot(vfPDFSamples, vfEstimateEyeEnd,'r--','LineWidth',0.5)

            %%%%% plot the Shuffle moving average
            EyeEndKdeShuff = F_ShuffTest_KDE(EyeEndTta,ReTime,fSigmaAvg,vfPDFSamples);
            EyeEndKdeShuffAvg = EyeEndKdeShuff.ShuffVkdeAve;
            EyeEndKdeShuffAll = EyeEndKdeShuff.ShuffVkde;
            EyeEndKdeUCI95Shuff = EyeEndKdeShuff.ShuffVkdeUCI95Ave;
            EyeEndKdeLCI95Shuff = EyeEndKdeShuff.ShuffVkdeLCI95Ave;

            % use boundedline to plot which can also skip the nan point
            [hl2,hp] = boundedline(vfPDFSamples,EyeEndKdeShuffAvg,[EyeEndKdeLCI95Shuff;EyeEndKdeUCI95Shuff]');
            set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
            set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.5,'EdgeColor','none')

            % % mark the data above or below chance level
            % % Above shuffle level
            % scatter(XAve(YAveBoots>(YAveUCI95Shuff+YAveShuff)),YAveBoots(YAveBoots>(YAveUCI95Shuff+YAveShuff)),'r.','LineWidth',10)
            % % Below shuffle level
            % scatter(XAve(YAveBoots<(YAveShuff-YAveLCI95Shuff)),YAveBoots(YAveBoots<(YAveShuff-YAveLCI95Shuff)),'r.','LineWidth',10)
            % try to use the more correct way to do this
            YAve_BootShuff_Diff = EyeEndKdeBootsAll - EyeEndKdeShuffAll;
            YAve_BootShuff_DiffLCI95 = prctile(YAve_BootShuff_Diff, 2.5);
            YAve_BootShuff_DiffUCI95 = prctile(YAve_BootShuff_Diff, 97.5);
            % Above chance level
            scatter(vfPDFSamples(YAve_BootShuff_DiffLCI95>0),EyeEndKdeBootsAvg(YAve_BootShuff_DiffLCI95>0),'r.','LineWidth',10)
            % Below chance level
            scatter(vfPDFSamples(YAve_BootShuff_DiffUCI95<0),EyeEndKdeBootsAvg(YAve_BootShuff_DiffUCI95<0),'r.','LineWidth',10)

            EyeEndKdeShuff.EyeEndKde_BootShuff_Diff = YAve_BootShuff_Diff;
            EyeEndKdeShuff.EyeEndKde_BootShuff_DiffLCI95 = YAve_BootShuff_DiffLCI95;
            EyeEndKdeShuff.EyeEndKde_BootShuff_DiffUCI95 = YAve_BootShuff_DiffUCI95;

            xticks(deg2rad([0,90,180,270,360]))
            xticklabels([90,180,270,0,90])
            xlim(deg2rad([-5,365]))

            ylim([0,0.5])

            title(SpdName{iCond});
            if iCond == 1
                xlabel('Eye Direction at Sacc End, °')
                ylabel('KDE')
            end
            set(gca,'Fontsize',16)

            % save data for each condition
            KDESpdE.Condi(iCond) = iCond;
            KDESpdE.datas1(iCond) = {datas1};
            % KDESpdE.datas1CCW(iCond) = {datas1CCW};
            % KDESpdE.datas1CW(iCond) = {datas1CW};
            KDESpdE.vfPDFSamples1(iCond) = {vfPDFSamples1};
            KDESpdE.vfPDFSamples(iCond) = {vfPDFSamples};
            KDESpdE.fSigma(iCond) = fSigmaAvg;
            KDESpdE.EyeEndTtaWrap(iCond) = {EyeEndTta};
            KDESpdE.vfEstimateEyeEnd(iCond) = {vfEstimateEyeEnd};
            KDESpdE.EyeEndKdeBoots(iCond) = {EyeEndKdeBoots};
            KDESpdE.EyeEndKdeShuff(iCond) = {EyeEndKdeShuff};
        end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.KDESpdE = KDESpdE;
    % 
    % % % save figure
    % savefig(gcf,[ResultDir,'KDESpdE_',PartInfo.Names{iSubj},'.fig']);
    % savebigPNG(gcf, [ResultDir,'KDESpdE_',PartInfo.Names{iSubj},'.png'])
end


%% 1.2 %%% remember to do this later!!! proove that I can combine CCW and flipped CW
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

t = tiledlayout('flow');

vfPDFSamples = DataAll1(1).sbd.KDEVelE_CWFlip.vfPDFSamples{1};
KDEAllAveCCW = zeros(4,length(vfPDFSamples));
KDEAllStdCCW = zeros(4,length(vfPDFSamples));
KDEAllAveflipCW = zeros(4,length(vfPDFSamples));
KDEAllStdflipCW = zeros(4,length(vfPDFSamples));

for iCond = CondIComp(1,2:end)
    nexttile
    % insert the data
    KDEAllCCW = zeros(SubjSize,length(vfPDFSamples));
    KDEAllflipCW = zeros(SubjSize,length(vfPDFSamples));
    hold on
    for iSubj = 1:SubjSize
        KDEVelE_CWFlip = DataAll1(iSubj).sbd.KDEVelE_CWFlip;
        % plot the CCW
        KDEAllCCW(iSubj,:) = KDEVelE_CWFlip.EyeEndKdeBoots{iCond}.SampVkdeAve;
        plot(vfPDFSamples,KDEAllCCW(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
        % plot the flipped CW
        KDEAllflipCW(iSubj,:) = KDEVelE_CWFlip.EyeEndKdeBoots{iCond+3}.SampVkdeAve;
        plot(vfPDFSamples,KDEAllflipCW(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','--','LineWidth',1)
    
    end
    KDEAllAveCCW(iCond,:) = mean(KDEAllCCW);
    KDEAllStdCCW(iCond,:) = std(KDEAllCCW);

    KDEAllAveflipCW(iCond,:) = mean(KDEAllflipCW);
    KDEAllStdflipCW(iCond,:) = std(KDEAllflipCW);

    %%%%% plot the average dir error %%%%%
    % use boundedline to plot which can also skip the nan point
    % plot the CCW
    [hl1,hp] = boundedline(vfPDFSamples,KDEAllAveCCW(iCond,:),KDEAllStdCCW(iCond,:));
    set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

    % plot the flipped CW
    [hl2,hp] = boundedline(vfPDFSamples,KDEAllAveflipCW(iCond,:),KDEAllStdflipCW(iCond,:));
    set(hl2,'color','k','LineStyle','--','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

    % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
    [clusters, p_values, ~, ~ ] = permutest(KDEAllCCW', KDEAllflipCW','true', 0.05, 1000, 'true');
    F_CartPlotSigBar_Cluster(clusters, vfPDFSamples, p_values, 0.05, 0.45);
    hold off

    legend([hl1,hl2],{'CCW','flipped CW'},'Box','on','AutoUpdate','off','FontSize',12,'Location','best')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([0,0.5])

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    if iCond == 1
        xlabel('Eye Dir at Sacc End, deg')
        ylabel('Sacc Cur')
    end

    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)

    GroupData.KDEEyeEnd_CCW_fCW.clusters{iCond} = clusters;
    GroupData.KDEEyeEnd_CCW_fCW.p_values{iCond} = p_values;

end

savefig(gcf,[ResultDir,'KDE_EyeEnd_CCW_fCW','.fig']);
savebigPNG(gcf, [ResultDir,'KDE_EyeEnd_CCW_fCW','.png'])

GroupData.KDEEyeEnd_CCW_fCW.XAve = vfPDFSamples;
GroupData.KDEEyeEnd_CCW_fCW.YBootsAllCCW = KDEAllCCW;
GroupData.KDEEyeEnd_CCW_fCW.YBootsAllflipCW = KDEAllflipCW;
GroupData.KDEEyeEnd_CCW_fCW.YBootsAllAveCCW = KDEAllAveCCW;
GroupData.KDEEyeEnd_CCW_fCW.YBootsAllStdCCW = KDEAllStdCCW;
GroupData.KDEEyeEnd_CCW_fCW.YBootsAllAveflipCW = KDEAllAveflipCW;
GroupData.KDEEyeEnd_CCW_fCW.YBootsAllStdflipCW = KDEAllStdflipCW;



%% 2. KDE, all participants, sinFit
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

t = tiledlayout('flow');

vfPDFSamples = DataAll1(1).sbd.KDESpdE.vfPDFSamples{1};
YBootsAllAve = zeros(height(DataAll1(1).sbd.KDESpdE),length(vfPDFSamples));
YBootsAllStd = zeros(height(DataAll1(1).sbd.KDESpdE),length(vfPDFSamples));
YShuffAllAve = zeros(height(DataAll1(1).sbd.KDESpdE),length(vfPDFSamples));
YShuffAllStd = zeros(height(DataAll1(1).sbd.KDESpdE),length(vfPDFSamples));

for iCond = CondIComp(1,1:end)
    nexttile
    % insert the data
    YBootsAll = zeros(SubjSize,length(vfPDFSamples));
    YShuffAll = zeros(SubjSize,length(vfPDFSamples));
    hold on

    %%%%% get the individual curvature shuffle
    for iSubj = 1:SubjSize
        KDESpdE = DataAll1(iSubj).sbd.KDESpdE;
        YBootsAll(iSubj,:) = KDESpdE.EyeEndKdeBoots{iCond}.SampVkdeAve;
        plot(vfPDFSamples,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    end
    YBootsAllAve(iCond,:) = mean(YBootsAll,'omitmissing');
    YBootsAllStd(iCond,:) = std(YBootsAll,'omitmissing');

    %%%%% plot the average cur %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(vfPDFSamples,YBootsAllAve(iCond,:),YBootsAllStd(iCond,:));
    set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

    %%%%% get the individual curvature shuffle
    for iSubj = 1:SubjSize
        KDESpdE = DataAll1(iSubj).sbd.KDESpdE;
        YShuffAll(iSubj,:) = KDESpdE.EyeEndKdeShuff{iCond}.ShuffVkdeAve;
        % plot(XAve,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    end
    YShuffAllAve(iCond,:) = mean(YShuffAll,'omitmissing');
    YShuffAllStd(iCond,:) = std(YShuffAll,'omitmissing');

    %%%%% plot the average shuffle dir error %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(vfPDFSamples,YShuffAllAve(iCond,:),YShuffAllStd(iCond,:));
    set(hl1,'color','k','LineStyle','--','LineWidth',2.5);
    set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.4,'EdgeColor','none')

    % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
    [clusters, p_values, ~, ~ ] = permutest(YBootsAll', YShuffAll','true', 0.05, 1000, 'true');
    F_CartPlotSigBar_Cluster(clusters, vfPDFSamples, p_values, 0.05, 0.4);
    hold off

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([0,0.5])

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    if iCond == 1
        xlabel('Eye Dir at Sacc End, deg')
        ylabel('KDE')
    end

    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)

    GroupData.KDESpdE_Avg.clusters{iCond} = clusters;
    GroupData.KDESpdE_Avg.p_values{iCond} = p_values;
end

% savefig(gcf,[ResultDir,'Cur_Eye_Spd_AllCondi_40_2_','.fig']);
% savebigPNG(gcf, [ResultDir,'Cur_Eye_Spd_AllCondi_40_2_','.png'])

GroupData.KDESpdE_Avg.vfPDFSamples = vfPDFSamples;
GroupData.KDESpdE_Avg.EyeEndKdeBootsAll = YBootsAll;
GroupData.KDESpdE_Avg.EyeEndKdeBootsAllAvg = YBootsAllAve;
GroupData.KDESpdE_Avg.EyeEndKdeBootsAllStd = YBootsAllStd;
GroupData.KDESpdE_Avg.EyeEndKdeShuffAll = YShuffAll;
GroupData.KDESpdE_Avg.EyeEndKdeShuffAllAvg = YShuffAllAve;
GroupData.KDESpdE_Avg.EyeEndKdeShuffAllStd = YShuffAllStd;

%% 3. the bootstrap and shuffling of circ_xcorr on KDE data, stationary and moving conditions

ReTime = 1000;
for iSubj = 1:SubjSize
    sbd = DataAll1(iSubj).sbd;
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);
    iSubFig = 0;

    % take the stationary condition
    vfPDFSamples = sbd.KDESpdE.vfPDFSamples{1};
    SampVkdeAve1 = sbd.KDESpdE.EyeEndKdeBoots{1}.SampVkdeAve;
    SampVkdeUCI95Ave1 = sbd.KDESpdE.EyeEndKdeBoots{1}.SampVkdeUCI95Ave;
    SampVkdeLCI95Ave1 = sbd.KDESpdE.EyeEndKdeBoots{1}.SampVkdeLCI95Ave;
    SampVkde1 = sbd.KDESpdE.EyeEndKdeBoots{1}.SampVkde;
    ShuffVkde1 = sbd.KDESpdE.EyeEndKdeShuff{1}.ShuffVkde;
    % % i'm going to regenerate the shuffle just to see if it make things better
    % ShuffVkde1 = (1/(2*pi))*ones(size(SampVkde1));

    for iCond = 2:4
        iSubFig = iSubFig+1;
        % vfPDFSamples = sbd.KDESpdE.XAve{iCond};
        SampVkdeAve = sbd.KDESpdE.EyeEndKdeBoots{iCond}.SampVkdeAve;
        SampVkdeUCI95Ave = sbd.KDESpdE.EyeEndKdeBoots{iCond}.SampVkdeUCI95Ave;
        SampVkdeLCI95Ave = sbd.KDESpdE.EyeEndKdeBoots{iCond}.SampVkdeLCI95Ave;
        SampVkde = sbd.KDESpdE.EyeEndKdeBoots{iCond}.SampVkde;
        ShuffVkde = sbd.KDESpdE.EyeEndKdeShuff{iCond}.ShuffVkde;

        %%%%% stationary and moving conditions %%%%%
        subplot(2,3,iSubFig)
        hold on
        xline(deg2rad([0,90,180,270,360]),'k--','LineWidth', 1)
        yline(0,'k--','LineWidth', 1)

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(vfPDFSamples,SampVkdeAve1,[SampVkdeLCI95Ave1;SampVkdeUCI95Ave1]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(1,:),'FaceAlpha',0.7,'EdgeColor','none')

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(vfPDFSamples,SampVkdeAve,[SampVkdeLCI95Ave;SampVkdeUCI95Ave]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.7,'EdgeColor','none')

        hold off

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim([0,0.5])

        title(LegText{iCond},'FontWeight','normal');
        if iCond == 2 
            xlabel('Eye Direction at Sacc End, °')
            ylabel('KDE')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        subplot(2,3,iSubFig+3);
        hold on
        XzBoots = F_BootSCircXCorr(vfPDFSamples, SampVkde, SampVkde1, SampVkde, ShuffVkde1, ReTime);
        % XrBoots = sbd.KDESpdE.XrBoots{iCond};

        % [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI95Diff]');
        [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI95Diff;XzBoots.zBootsUCI95Diff]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

        % [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI95Diff]');
        [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI95Diff;XzBoots.zShuffUCI95Diff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')


        lagsX = XzBoots.lagsX;
        % lagsX = cumsum(XAve(2:end) - XAve);
        % lagsX = [-fliplr(lagsX),0,lagsX];
        % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
        % [r, ~, ~] = circxcorr(YBoots, YBootssta, length(XAve)-1, 'loop');
        % % [r,~] = cxcorr(YBootsDeMean,YBootsstaDeMean);
        % r = sbd.KDESpdE.r_Avg{iCond};
        % scatter(lagsX,r,50,colorRGB2(iCond,:),'MarkerFaceColor','none','LineWidth',0.3)

        uistack(hl1, 'top')

        % mark the significancy
        % pmask = XzBoots.zDiffLCI95 >=0 | XzBoots.zDiffUCI95 <=0; % sig ==1, non sig ==0
        % mark the significancy where 0.1 is significant
        pmask = XzBoots.zDiffLCI95 >=0 | XzBoots.zDiffUCI95 <=0; % sig ==1, non sig ==0
        pmask = ~pmask;
        % pmask = sbd.KDESpdE.pmask{iCond};
        F_CartPlotSigBar(lagsX, pmask, alpha, 1.8);

        % check the closet peak r and see if its sig
        zAvg = XzBoots.zBootsAvg;
        % find the local peak
        [zmaxs, Locs] = findpeaks(zAvg,'MinPeakDistance', 10);
        % only cares about the positive relationship
        Locs(zmaxs<0) = []; zmaxs(zmaxs<0) = [];
        lagsXmaxs = lagsX(Locs);
        % find the coset peak close to zero
        [~,Idx_Close0] = min(abs(lagsXmaxs));
        zmax = zmaxs(Idx_Close0);
        zlagsXmax = lagsXmaxs(Idx_Close0);
        zLocMax = Locs(Idx_Close0);
        % find if at this closet peak the p is significant
        zpmax = pmask(zLocMax);
        % plot the prak r line
        if zpmax < 1
            xline(zlagsXmax,'k-','LineWidth',1)
        else
            xline(zlagsXmax,'k--','LineWidth',1)
        end
        text(deg2rad(200),-1.6,{['z=',num2str(zmax,'%.2f')],['lags=',num2str(rad2deg(zlagsXmax),'%.2f')]},'FontSize',14);

        hold off
        xticks(deg2rad(-360:90:360))
        xticklabels(-360:90:360)
        ylim([-2,2])
        xline(deg2rad(-360:90:360),'LineWidth',0.8,'LineStyle',':');
        yline(0,'LineWidth',0.8,'LineStyle',':')
        if iCond == 2
            xlabel('Rotation')
            % ylabel('r, normalized xcorr')
            ylabel('z, cxcorr')
        end
        set(gca,'Fontsize',16)
        %
        % save the data into sbd.KDESpdE

        sbd.KDESpdE.XzBoots_M2S{iCond} = XzBoots;
        % sbd.KDESpdE.zpmask_M2S_90{iCond} = pmask; % CI at 90 % instead of 95
        % sbd.KDESpdE.zlagsX_Avg_M2S_90{iCond} = lagsX;
        sbd.KDESpdE.zpmask_M2S{iCond} = pmask;
        sbd.KDESpdE.zlagsX_Avg_M2S{iCond} = lagsX;
        sbd.KDESpdE.zmaxs_M2S{iCond} = zmaxs;
        sbd.KDESpdE.zLocs_M2S{iCond} = Locs;
        sbd.KDESpdE.zlagsXmaxs_M2S{iCond} = lagsXmaxs;
        sbd.KDESpdE.zmax_M2S(iCond) = zmax;
        sbd.KDESpdE.zlagsXmax_M2S(iCond) = zlagsXmax;
        sbd.KDESpdE.zLocMax_M2S(iCond) = zLocMax;
        sbd.KDESpdE.zpmax_M2S(iCond) = zpmax;

    end
    sgtitle(PartInfo.Names{iSubj})

    DataAll1(iSubj).sbd.KDESpdE = sbd.KDESpdE;
    % % save this figure: phase shift from
    savefig(gcf,[ResultDir,'EyeEndKDE_Spd_Circxcorr_r2z_Stat_',PartInfo.Names{iSubj},'_1.fig']);
    savebigPNG(gcf, [ResultDir,'EyeEndKDE_Spd_Circxcorr_r2z_Stat_',PartInfo.Names{iSubj},'_1.png'])
end

%% 4. the bootstrap and shuffling of circ_xcorr on direction error data, between moving conditions
ReTime = 1000;
CompGrp = [3,2;4,2;4,3]; %30 with 15, 45 with 15, 45 with 30
CompGrpTt = {'30 to 15','45 to 15', '45 to 30'};
for iSubj = 1:SubjSize
    sbd = DataAll1(iSubj).sbd;
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);

    for iComp = 1:3 % length of compgrp
        iCond1 = CompGrp(iComp,1); iCond2 = CompGrp(iComp,2);
        % take the moving condition data 1
        % vfPDFSamples = sbd.KDESpdE.vfPDFSamples{1};
        SampVkdeAve1 = sbd.KDESpdE.EyeEndKdeBoots{iCond1}.SampVkdeAve;
        SampVkdeUCI95Ave1 = sbd.KDESpdE.EyeEndKdeBoots{iCond1}.SampVkdeUCI95Ave;
        SampVkdeLCI95Ave1 = sbd.KDESpdE.EyeEndKdeBoots{iCond1}.SampVkdeLCI95Ave;
        SampVkde1 = sbd.KDESpdE.EyeEndKdeBoots{iCond1}.SampVkde;
        ShuffVkde1 = sbd.KDESpdE.EyeEndKdeShuff{iCond1}.ShuffVkde;
        % take the moving condition data 2
        SampVkdeAve2 = sbd.KDESpdE.EyeEndKdeBoots{iCond2}.SampVkdeAve;
        SampVkdeUCI95Ave2 = sbd.KDESpdE.EyeEndKdeBoots{iCond2}.SampVkdeUCI95Ave;
        SampVkdeLCI95Ave2 = sbd.KDESpdE.EyeEndKdeBoots{iCond2}.SampVkdeLCI95Ave;
        SampVkde2 = sbd.KDESpdE.EyeEndKdeBoots{iCond2}.SampVkde;
        ShuffVkde2 = sbd.KDESpdE.EyeEndKdeShuff{iCond2}.ShuffVkde;

        %%%%% stationary and moving conditions %%%%%
        subplot(2,3,iComp)
        hold on
        xline(deg2rad([0,90,180,270,360]),'k--','LineWidth', 1)
        yline(0,'k--','LineWidth', 1)

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(vfPDFSamples,SampVkdeAve1,[SampVkdeLCI95Ave1;SampVkdeUCI95Ave1]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(1,:),'FaceAlpha',0.7,'EdgeColor','none')

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(vfPDFSamples,SampVkdeAve2,[SampVkdeLCI95Ave2;SampVkdeUCI95Ave2]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.7,'EdgeColor','none')

        hold off

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim([0,0.5])

        title(CompGrpTt{iComp},'FontWeight','normal');
        if iComp == 1
            xlabel('Eye Direction at Sacc End, °')
            ylabel('KDE')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        subplot(2,3,iComp+3);
        hold on
        XzBoots = F_BootSCircXCorr(vfPDFSamples, SampVkde1, SampVkde2, SampVkde1, ShuffVkde2, ReTime);
        % XzBoots = sbd.KDESpdE.XrBoots_M2M{iComp};

        [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI95Diff;XzBoots.zBootsUCI95Diff]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB(iCond1,:),'FaceAlpha',0.6,'EdgeColor','none')

        [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI95Diff;XzBoots.zShuffUCI95Diff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

        lagsX = XzBoots.lagsX;
        % % lagsX = cumsum(XAve1(2:end) - XAve1);
        % % lagsX = [-fliplr(lagsX),0,lagsX];
        % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
        % [r, ~, ~] = circxcorr(YBoots1, YBoots2, length(XAve1)-1, 'loop');
        % % [r,~] = cxcorr(YBootsDeMean,YBootsstaDeMean);
        % r = sbd.KDESpdE.r_Avg_M2M{iComp};
        % scatter(lagsX,r,50,colorRGB2(iCond1,:),'MarkerFaceColor','none','LineWidth',0.3)

        uistack(hl1, 'top')

        % % mark the significancy
        pmask = XzBoots.zDiffLCI95 >=0 | XzBoots.zDiffUCI95 <=0; % sig ==1, non sig ==0
        pmask = ~pmask;
        % pmask = sbd.KDESpdE.pmask_M2M{iComp};
        F_CartPlotSigBar(lagsX, pmask, alpha, 1.8);

        % check the closet peak r and see if its sig
        zAvg = XzBoots.zBootsAvg;
        % find the local peak
        [zmaxs, Locs] = findpeaks(zAvg,'MinPeakDistance', 10);
        % only cares about the positive relationship
        Locs(zmaxs<0) = []; zmaxs(zmaxs<0) = [];
        lagsXmaxs = lagsX(Locs);
        % find the coset peak close to zero
        [~,Idx_Close0] = min(abs(lagsXmaxs));
        zmax = zmaxs(Idx_Close0);
        zlagsXmax = lagsXmaxs(Idx_Close0);
        zLocMax = Locs(Idx_Close0);
        % find if at this closet peak the p is significant
        zpmax = pmask(zLocMax);
        % plot the prak r line
        if zpmax < 1
            xline(zlagsXmax,'k-','LineWidth',1)
        else
            xline(zlagsXmax,'k--','LineWidth',1)
        end
        text(deg2rad(200),-1.6,{['r=',num2str(zmax,'%.2f')],['lags=',num2str(rad2deg(zlagsXmax),'%.2f')]},'FontSize',14);

        hold off
        xticks(deg2rad(-360:90:360))
        xticklabels(-360:90:360)
        ylim([-2,2])
        xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
        if iComp == 1
            xlabel('Rotation')
            % ylabel('r, normalized xcorr')
            ylabel('z, cxcorr')
        end
        set(gca,'Fontsize',16)
        %
        % save the data into sbd.KDESpdE
        %
        % sbd.KDESpdE.CompGrp{iComp} = CompGrp;
        % sbd.KDESpdE.XrBoots_M2M{iComp} = XrBoots;
        % sbd.KDESpdE.pmask_M2M{iComp} = pmask;
        % sbd.KDESpdE.lagsX_Avg_M2M{iComp} = lagsX;
        % sbd.KDESpdE.r_Avg_M2M{iComp} = r;
        % sbd.KDESpdE.rmaxs_M2M{iComp} = zmaxs;
        % sbd.KDESpdE.Locs_M2M{iComp} = Locs;
        % sbd.KDESpdE.lagsXmaxs_M2M{iComp} = lagsXmaxs;
        % sbd.KDESpdE.rmax_M2M(iComp) = zmax;
        % sbd.KDESpdE.lagsXmax_M2M(iComp) = lagsXmax;
        % sbd.KDESpdE.LocMax_M2M(iComp) = LocMax;
        % sbd.KDESpdE.pmax_M2M(iComp) = pmax;
        sbd.KDESpdE.XzBoots_M2M{iComp} = XzBoots;
        % sbd.KDESpdE.zpmask_M2M_90{iComp} = pmask;
        sbd.KDESpdE.zpmask_M2M{iComp} = pmask;
        sbd.KDESpdE.zlagsX_Avg_M2M{iComp} = lagsX;
        sbd.KDESpdE.zmaxs_M2M{iComp} = zmaxs;
        sbd.KDESpdE.zLocs_M2M{iComp} = Locs;
        sbd.KDESpdE.zlagsXmaxs_M2M{iComp} = lagsXmaxs;
        sbd.KDESpdE.zmax_M2M(iComp) = zmax;
        sbd.KDESpdE.zlagsXmax_M2M(iComp) = zlagsXmax;
        sbd.KDESpdE.zLocMax_M2M(iComp) = zLocMax;
        sbd.KDESpdE.zpmax_M2M(iComp) = zpmax;

    end
    sgtitle(PartInfo.Names{iSubj})
    %
    DataAll1(iSubj).sbd.KDESpdE = sbd.KDESpdE;
    % % save this figure: phase shift from
    savefig(gcf,[ResultDir,'EyeEndKDE_Spd_Circxcorr_r2z_Stat_M2M_',PartInfo.Names{iSubj},'_1.fig']);
    savebigPNG(gcf, [ResultDir,'EyeEndKDE_Spd_Circxcorr_r2z_Stat_M2M_',PartInfo.Names{iSubj},'_1.png'])
end



%% 5. the ppl level of R value observation and chance on direction error, stationary to moving
iCond = 0;
ReTime = 1000;

% take all the bootstrap pool and shuffle pool from each subj
KDEBootsPoolAll = cell(4,1);
KDEShuffPoolAll = cell(4,1);
for iSubj = 1:SubjSize
    KDESpdE = DataAll1(iSubj).sbd.KDESpdE;
    for iCond = CondIComp(1,:)
        KDEBootsPoolAll{iCond}{iSubj} = KDESpdE.EyeEndKdeBoots{iCond}.SampVkde;
        KDEShuffPoolAll{iCond}{iSubj} = KDESpdE.EyeEndKdeShuff{iCond}.ShuffVkde;
    end
end
GroupData.KDESpdE_Avg.KDEBootsPoolAll = KDEBootsPoolAll;
GroupData.KDESpdE_Avg.KDEShuffPoolAll = KDEShuffPoolAll;

vfPDFSamples = GroupData.KDESpdE_Avg.vfPDFSamples;
% KDEBootsPoolAll = GroupData.KDESpdE_Avg.KDEBootsPoolAll;
% KDEShuffPoolAll = GroupData.KDESpdE_Avg.KDEShuffPoolAll;
EyeEndKdeBootsAllAvg = GroupData.KDESpdE_Avg.EyeEndKdeBootsAllAvg;
EyeEndKdeBootsAllStd = GroupData.KDESpdE_Avg.EyeEndKdeBootsAllStd;
EyeEndKdeShuffAllAvg = GroupData.KDESpdE_Avg.EyeEndKdeShuffAllAvg;
EyeEndKdeShuffAllStd = GroupData.KDESpdE_Avg.EyeEndKdeShuffAllStd;

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);
iSubFig = 0;

EyeEndKdeBootsAllAvgSta = EyeEndKdeBootsAllAvg(1,:);
EyeEndKdeBootsAllStdSta = EyeEndKdeBootsAllStd(1,:);
EyeEndKdeShuffAllAvgSta = EyeEndKdeShuffAllAvg(1,:);
EyeEndKdeShuffAllStdSta = EyeEndKdeShuffAllStd(1,:);

for iCond = CondIComp(1,2:end)
    iSubFig = iSubFig+1;

    %%%%% plot the average dir error %%%%%
    subplot(2,3,iSubFig)
    hold on
    % use boundedline to plot which can also skip the nan point
    % plot stationary condition
    [hl1,hp] = boundedline(vfPDFSamples,EyeEndKdeBootsAllAvgSta,EyeEndKdeBootsAllStdSta);
    set(hl1,'color',colorRGB2(1,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB2(1,:),'FaceAlpha',0.3,'EdgeColor','none')

    [hl2,hp] = boundedline(vfPDFSamples,EyeEndKdeBootsAllAvg(iCond,:),EyeEndKdeBootsAllStd(iCond,:));
    set(hl2,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([-0.3,0.3])

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    legend([hl1,hl2],{SpdName{1},SpdName{iCond}},'Box','Off','AutoUpdate','off','FontSize',15)

    title(SpdName{iCond},'FontWeight','normal');
    if iCond == 2 || iCond == 5
        xlabel('Eye Direction at Sacc End, °')
        ylabel('Eye End KDE')
    end
    set(gca,'Fontsize',16)

    %%%%% xcorr normalized one %%%%%
    % have to remove the nan ones
    subplot(2,3,iSubFig+3);
    hold on
    XzBoots = F_BootSCircXCorrPPL(vfPDFSamples,KDEBootsPoolAll{iCond}, KDEBootsPoolAll{1},...
        KDEBootsPoolAll{iCond}, KDEShuffPoolAll{1}, ReTime);
    % XzBoots = GroupData.KDESpdE_Avg.XrBootsM2S{iCond};

    [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI95Diff;XzBoots.zBootsUCI95Diff]');
    set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
    set(hp,'FaceColor',colorRGB(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

    [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI95Diff;XzBoots.zShuffUCI95Diff]');
    set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
    set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

    % lagsX = cumsum(XAve(2:end) - XAve);
    % lagsX = [-fliplr(lagsX),0,lagsX];
    %
    % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
    % [r, p, ~] = circxcorr(EyeEndKdeBootsAllAvg(iCond,:), EyeEndKdeBootsAllAvgSta, length(XAve)-1, 'loop');
    lagsX = XzBoots.lagsX;
    % r = GroupData.KDESpdE_Avg.r_AvgM2S{iCond};

    % scatter(lagsX,r,50,colorRGB2(iCond,:),'MarkerFaceColor','none','LineWidth',0.3)

    uistack(hl1, 'top')

    % % mark the significancy
    % pmask = XrBoots.rDiffLCI95 >=0 | XrBoots.rDiffUCI95 <=0; % sig ==1, non sig ==0
    % pmask = ~pmask;
    pmask = XzBoots.zDiffLCI95 >=0 | XzBoots.zDiffUCI95 <=0; % sig ==1, non sig ==0
    pmask = ~pmask;
    % pmask = GroupData.KDESpdE_Avg.pmaskM2S{iCond};
    F_CartPlotSigBar(lagsX, pmask, alpha, 1.8);

    % check the closet peak r and see if its sig
    zAvg = XzBoots.zBootsAvg;
    % find the local peak
    [zmaxs, Locs] = findpeaks(zAvg,'MinPeakDistance', 10);
    % only cares about the positive relationship
    Locs(zmaxs<0) = []; zmaxs(zmaxs<0) = [];
    lagsXmaxs = lagsX(Locs);
    % find the coset peak close to zero
    [~,Idx_Close0] = min(abs(lagsXmaxs));
    zmax = zmaxs(Idx_Close0);
    zlagsXmax = lagsXmaxs(Idx_Close0);
    zLocMax = Locs(Idx_Close0);
    % find if at this closet peak the p is significant
    zpmax = pmask(zLocMax);
    % plot the prak r line
    if zpmax < 1
        xline(zlagsXmax,'k-','LineWidth',1)
    else
        xline(zlagsXmax,'k--','LineWidth',1)
    end
    text(deg2rad(200),-1.6,{['z=',num2str(zmax,'%.2f')],['lags=',num2str(rad2deg(zlagsXmax),'%.2f')]},'FontSize',14);

    xticks(deg2rad(-360:90:360))
    xticklabels(-360:90:360)
    ylim([-2,2])
    xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
    if iCond == 2
        xlabel('Phase Shift')
        ylabel('z, cxcorr')
    end
    set(gca,'Fontsize',16)
    hold off

    % % GroupData.KDESpdE_Avg.XrBootsM2S{iCond} = XrBoots;
    % % GroupData.KDESpdE_Avg.pmaskM2S{iCond} = pmask;
    % % GroupData.KDESpdE_Avg.lagsXM2S{iCond} = lagsX;
    % % GroupData.KDESpdE_Avg.r_AvgM2S{iCond} = r;
    GroupData.KDESpdE_Avg.XzBoots_M2S{iCond} = XzBoots;
    % GroupData.KDESpdE_Avg.zpmask_M2S_90{iCond} = pmask;
    GroupData.KDESpdE_Avg.zpmask_M2S{iCond} = pmask;
    GroupData.KDESpdE_Avg.zmaxs_M2S{iCond} = zmaxs;
    GroupData.KDESpdE_Avg.zLocs_M2S{iCond} = Locs;
    GroupData.KDESpdE_Avg.zlagsXmaxs_M2S{iCond} = lagsXmaxs;
    GroupData.KDESpdE_Avg.zmax_M2S(iCond) = zmax;
    GroupData.KDESpdE_Avg.zlagsXmax_M2S(iCond) = zlagsXmax;
    GroupData.KDESpdE_Avg.zLocMax_M2S(iCond) = zLocMax;
    GroupData.KDESpdE_Avg.zpmax_M2S(iCond) = zpmax;

end
savefig(gcf,[ResultDir,'EyeEndKDE_Circxcorr_All_r2z_Stat_1','.fig']);
savebigPNG(gcf, [ResultDir,'EyeEndKDE_Circxcorr_All_r2z_Stat_1','.png']);

%% 6. the ppl level of R value observation and chance on direction error, moving to moving
ReTime = 1000;
CompGrp = [3,2;4,2;4,3]; %30 with 15, 45 with 15, 45 with 30

vfPDFSamples = GroupData.KDESpdE_Avg.vfPDFSamples;
KDEBootsPoolAll = GroupData.KDESpdE_Avg.KDEBootsPoolAll;
KDEShuffPoolAll = GroupData.KDESpdE_Avg.KDEShuffPoolAll;
EyeEndKdeBootsAllAvg = GroupData.KDESpdE_Avg.EyeEndKdeBootsAllAvg;
EyeEndKdeBootsAllStd = GroupData.KDESpdE_Avg.EyeEndKdeBootsAllStd;
EyeEndKdeShuffAllAvg = GroupData.KDESpdE_Avg.EyeEndKdeShuffAllAvg;
EyeEndKdeShuffAllStd = GroupData.KDESpdE_Avg.EyeEndKdeShuffAllStd;

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);

for iComp = 1:3 % length of compgrp
    iCond1 = CompGrp(iComp,1); iCond2 = CompGrp(iComp,2);

    % take moving grp 1
    KDEBootsPoolAll1 = KDEBootsPoolAll{iCond1};
    KDEShuffPoolAll1 = KDEShuffPoolAll{iCond1};
    EyeEndKdeBootsAllAvg1 = EyeEndKdeBootsAllAvg(iCond1,:);
    EyeEndKdeBootsAllStd1 = EyeEndKdeBootsAllStd(iCond1,:);
    EyeEndKdeShuffAllAvg1 = EyeEndKdeShuffAllAvg(iCond1,:);
    EyeEndKdeShuffAllStd1 = EyeEndKdeShuffAllStd(iCond1,:);

    % take moving grp 2
    KDEBootsPoolAll2 = KDEBootsPoolAll{iCond2};
    KDEShuffPoolAll2 = KDEShuffPoolAll{iCond2};
    EyeEndKdeBootsAllAvg2 = EyeEndKdeBootsAllAvg(iCond2,:);
    EyeEndKdeBootsAllStd2 = EyeEndKdeBootsAllStd(iCond2,:);
    EyeEndKdeShuffAllAvg2 = EyeEndKdeShuffAllAvg(iCond2,:);
    EyeEndKdeShuffAllStd2 = EyeEndKdeShuffAllStd(iCond2,:);

    %%%%% plot the average dir error %%%%%
    subplot(2,3,iComp)
    hold on
    % use boundedline to plot which can also skip the nan point
    % plot stationary condition
    [hl1,hp] = boundedline(vfPDFSamples,EyeEndKdeBootsAllAvg1,EyeEndKdeBootsAllStd1);
    set(hl1,'Color',colorRGB2(iCond1,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB1(iCond1,:),'FaceAlpha',0.5,'EdgeColor','none')

    [hl2,hp] = boundedline(vfPDFSamples,EyeEndKdeBootsAllAvg2,EyeEndKdeBootsAllStd2);
    set(hl2,'color',colorRGB2(iCond2,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB1(iCond2,:),'FaceAlpha',0.5,'EdgeColor','none')
    uistack(hl1, 'top')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([0,0.5])

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    legend([hl1,hl2],{SpdName{iCond1},SpdName{iCond2}},'Box','Off','AutoUpdate','off','FontSize',15)

    title(CompGrpTt{iComp},'FontWeight','normal');
    if iComp == 1
        xlabel('Eye Direction at Sacc End, °')
        ylabel('Eye End KDE')
    end
    set(gca,'Fontsize',16)

    %%%%% xcorr normalized one %%%%%
    % have to remove the nan ones
    subplot(2,3,iComp+3);
    hold on
    XzBoots = F_BootSCircXCorrPPL(vfPDFSamples,KDEBootsPoolAll1, KDEBootsPoolAll2, KDEBootsPoolAll1, KDEShuffPoolAll2, ReTime);

    % XzBoots = GroupData.CurEyeSpdEAvg_40_2.XrBootsM2M{iComp};

    [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI95Diff;XzBoots.zBootsUCI95Diff]');
    set(hl1,'color','k','LineStyle','-','LineWidth',1);
    set(hp,'FaceColor',colorRGB(iCond1,:),'FaceAlpha',0.6,'EdgeColor','none')

    [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI95Diff;XzBoots.zShuffUCI95Diff]');
    set(hl2,'color','k','LineStyle','--','LineWidth',1);
    set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

    % lagsX = cumsum(XAve(2:end) - XAve);
    % lagsX = [-fliplr(lagsX),0,lagsX];
    % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
    % [r, ~, ~] = circxcorr(EyeEndKdeBootsAllAvg1, EyeEndKdeBootsAllAvg2, length(XAve)-1, 'loop');
    % % scatter(lagsX,r,50,colorRGB2(iCond1,:),'MarkerFaceColor','none','LineWidth',0.3)
    lagsX = XzBoots.lagsX;
    % r = GroupData.DirErrTargSpdTAzvg_40_2.r_AvgM2M{iComp};

    uistack(hl1, 'top')

    % % mark the significancy
    % pmask = XrBoots.rDiffLCI95 >=0 | XrBoots.rDiffUCI95 <=0; % sig ==1, non sig ==0
    % pmask = ~pmask;
    pmask = XzBoots.zDiffLCI95 >=0 | XzBoots.zDiffUCI95 <=0; % sig ==1, non sig ==0
    pmask = ~pmask;
    % pmask = GroupData.CurEyeSpdEAvg_40_2.pmaskM2M{iComp};
    F_CartPlotSigBar(lagsX, pmask, 0.05, 1.8);

    % check the closet peak r and see if its sig
    zAvg = XzBoots.zBootsAvg;
    % find the local peak
    [zmaxs, Locs] = findpeaks(zAvg,'MinPeakDistance', 10);
    % only cares about the positive relationship
    Locs(zmaxs<0) = []; zmaxs(zmaxs<0) = [];
    lagsXmaxs = lagsX(Locs);
    % find the coset peak close to zero
    [~,Idx_Close0] = min(abs(lagsXmaxs));
    zmax = zmaxs(Idx_Close0);
    zlagsXmax = lagsXmaxs(Idx_Close0);
    zLocMax = Locs(Idx_Close0);
    % find if at this closet peak the p is significant
    zpmax = pmask(zLocMax);
    % plot the prak r line
    if zpmax < 1
        xline(zlagsXmax,'k-','LineWidth',1)
    else
        xline(zlagsXmax,'k--','LineWidth',1)
    end
    text(deg2rad(200),-1.6,{['z=',num2str(zmax,'%.2f')],['lags=',num2str(rad2deg(zlagsXmax),'%.2f')]},'FontSize',14);

    xticks(deg2rad(-360:90:360))
    xticklabels(-360:90:360)
    ylim([-2,2])
    xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
    if iComp == 1
        xlabel('Rotation')
        ylabel('z, cxcorr')
    end
    set(gca,'Fontsize',16)
    hold off

    % GroupData.CurEyeSpdEAvg_40_2.CompGrp{iComp} = CompGrp;
    % GroupData.CurEyeSpdEAvg_40_2.XrBootsM2M{iComp} = XrBoots;
    % GroupData.CurEyeSpdEAvg_40_2.pmaskM2M{iComp} = pmask;
    % GroupData.CurEyeSpdEAvg_40_2.lagsXM2M{iComp} = lagsX;
    % GroupData.CurEyeSpdEAvg_40_2.r_AvgM2M{iComp} = r;
    GroupData.KDESpdE_Avg.XzBoots_M2M{iComp} = XzBoots;
    % GroupData.CurEyeSpdEAvg_40_2.zpmask_M2M_90{iComp} = pmask;
    GroupData.KDESpdE_Avg.zpmask_M2M{iComp} = pmask;
    GroupData.KDESpdE_Avg.zmaxs_M2M{iComp} = zmaxs;
    GroupData.KDESpdE_Avg.zLocs_M2M{iComp} = Locs;
    GroupData.KDESpdE_Avg.zlagsXmaxs_M2M{iComp} = lagsXmaxs;
    GroupData.KDESpdE_Avg.zmax_M2M(iComp) = zmax;
    GroupData.KDESpdE_Avg.zlagsXmax_M2M(iComp) = zlagsXmax;
    GroupData.KDESpdE_Avg.zLocMax_M2M(iComp) = zLocMax;
    GroupData.KDESpdE_Avg.zpmax_M2M(iComp) = zpmax;

end
savefig(gcf,[ResultDir,'EyeEndKDE_Circxcorr_All_r2z_Stat_M2M_1','.fig']);
savebigPNG(gcf, [ResultDir,'EyeEndKDE_Circxcorr_All_r2z_Stat_M2M_1','.png']);

%% 7. summary the significant locations (pmask location) for dir error
iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,62,992,810]);

CurEyeSpdEAvg_40_2 = GroupData.KDESpdE_Avg;
Circ_Corr_CompGrp = GroupData.DirErrTargSpdTAvg_40_2.Circ_Corr_CompGrp;
% define color
colorData = colorRGB(Circ_Corr_CompGrp(:,1),:); % normal
colorData1 = colorRGB1(Circ_Corr_CompGrp(:,1),:); % light
colorData2 = colorRGB2(Circ_Corr_CompGrp(:,1),:); % Dark
CompGrpTitle = {'15 to Sta','30 to Sta','45 to Sta','30 to 15','45 to 15','45 to 30'};

% Define subplots order
suborder = [1 2 3 5 6 7 4 8];

lagsX = rad2deg(CurEyeSpdEAvg_40_2.XzBoots_M2M{1}.lagsX);
zpmask_M2SAvg = CurEyeSpdEAvg_40_2.zpmask_M2S(2:end);
zpmask_M2MAvg = CurEyeSpdEAvg_40_2.zpmask_M2M(1:end);
zpmaskAvg = [zpmask_M2SAvg, zpmask_M2MAvg];
zpmaskAvg_zPst = cell(size(zpmaskAvg));

z_M2SAvg = cell(1,3); z_M2MAvg = cell(1,3);
for iCond = 2:4
    % take the stationary condition z value first
    z_M2SAvg{iCond-1} = CurEyeSpdEAvg_40_2.XzBoots_M2S{iCond}.zBootsAvg;
    % then take the moving conditions
    z_M2MAvg{iCond-1} = CurEyeSpdEAvg_40_2.XzBoots_M2M{iCond-1}.zBootsAvg;
end
z_Avg = [z_M2SAvg,z_M2MAvg];

% save all single subject data...
zpmask_All = cell(1,length(Circ_Corr_CompGrp));
zAll_All = cell(1,length(Circ_Corr_CompGrp));
zShuffAll_All = cell(1,length(Circ_Corr_CompGrp));
zpmask_zPst_All = cell(1,length(Circ_Corr_CompGrp));

for iSubj = 1:SubjSize
    KDESpdE = DataAll1(iSubj).sbd.KDESpdE;
    zpmask_M2S = KDESpdE.zpmask_M2S(2:end);
    zpmask_M2M = KDESpdE.zpmask_M2M(1:end-1);
    zpmask = [zpmask_M2S;zpmask_M2M];

    z_M2S = cell(1,3); z_M2M = cell(1,3);
    % also need to save the shuffle results
    zShuff_M2S = cell(1,3); zShuff_M2M = cell(1,3);
    for iCond = 1:3
        % take the stationary condition z value first
        z_M2S{iCond} = KDESpdE.XzBoots_M2S{iCond+1}.zBootsAvg;
        zShuff_M2S{iCond} = KDESpdE.XzBoots_M2S{iCond+1}.zShuffAvg;
        % then take the moving conditions
        z_M2M{iCond} = KDESpdE.XzBoots_M2M{iCond}.zBootsAvg;
        zShuff_M2M{iCond} = KDESpdE.XzBoots_M2M{iCond}.zShuffAvg;
    end
    zAll = [z_M2S,z_M2M];
    zShuffAll = [zShuff_M2S, zShuff_M2M];

    % plot the results now, only cares about the z value above zero
    
    for iComp = 1:6
        zpmask_zPst = cell(size(zpmask));
        zpmask1 = zpmask{iComp};
        % where z value < 0, don't consider this significance
        zpmask1(zAll{iComp}<0) = 1;
        % save the value
        zpmask_zPst{iComp} = zpmask1;

        zpmask_All{iComp}(iSubj,:) = zpmask{iComp};
        zAll_All{iComp}(iSubj,:) = zAll{iComp};
        zShuffAll_All{iComp}(iSubj,:) = zShuffAll{iComp};
        zpmask_zPst_All{iComp}(iSubj,:) = zpmask_zPst{iComp};

        % plot the significancy
        subplot(2,4,suborder(iComp))
        hold on
        F_CartPlotSigBar(lagsX, zpmask1, alpha, iSubj);
        hold off
    end
    % 
    % % save the variable
    % KDESpdE.zpmask = zpmask;
    % KDESpdE.zAll = zAll;
    % KDESpdE.zpmask_zPst = zpmask_zPst;
    % DataAll1(iSubj).sbd.KDESpdE = KDESpdE;
end

% add the summary results on subplot 4 and 8
% pre define some variables
pLocX = cell(size(zpmaskAvg));
pLocX_avg = zeros(size(zpmaskAvg));

for iComp = 1:6
    subplot(2,4,suborder(iComp))
    hold on
    xline(0,'--','color',[0.6 0.6 0.6])
    % also plot the avg result at the very top
    zpmaskAvg1 = zpmaskAvg{iComp};
    zpmaskAvg1(z_Avg{iComp}<0) = 1;
    zpmaskAvg_zPst{iComp} = zpmaskAvg1;
    F_CartPlotSigBar(lagsX, zpmaskAvg1, alpha, iSubj+2);

    xticks(-360:90:360)
    xticklabels(-360:90:360)
    xlim([-360,360])
    ylim([0.5,15.5])
    yticks([1:1:13,15])
    yticklabels({'1','2','3','4','5','6','7','8','9','10','11','12','13','Avg'})
    hold off

    if iComp ==1
        xlabel('Rotations, deg')
        ylabel('Subjects ID')
    end

    title(CompGrpTitle{iComp},'FontWeight','normal')
    set(gca,'Fontsize',13)
    % plot the stationary first
    % find the zpmaskAvg within [-90,90]deg range
    zpmaskAvg_2zero = zpmaskAvg_zPst{iComp}(lagsX <=90 & lagsX >=-90);
    lagsX_2zero = lagsX(lagsX <=90 & lagsX >=-90);
    pLocIdx = zpmaskAvg_2zero <= alpha;
    pLocX{iComp} = lagsX_2zero(pLocIdx);
    pLocX_avg(iComp) = mean(pLocX{iComp});

    if iComp <=3
        iSub = 4;
    else
        iSub = 8;
    end
    subplot(2,4,iSub)
    hold on
    plot(iComp*ones(size(pLocX{iComp})), pLocX{iComp}, '-', 'LineWidth', 5, 'Color', [0.8 0.8 0.8]);
    scatter(iComp,pLocX_avg(iComp),200,colorData2(iComp,:),'Marker','*','LineWidth',1.5);
    hold off
end

% save the variables
CurEyeSpdEAvg_40_2.zpmask_All = zpmask_All;
CurEyeSpdEAvg_40_2.zAll_All = zAll_All;
CurEyeSpdEAvg_40_2.zShuffAll_All = zShuffAll_All;
CurEyeSpdEAvg_40_2.zpmask_zPst_All = zpmask_zPst_All;
CurEyeSpdEAvg_40_2.zpmaskAvg = zpmaskAvg;
CurEyeSpdEAvg_40_2.z_Avg = z_Avg;
CurEyeSpdEAvg_40_2.zpmask_zPst = zpmaskAvg_zPst;
CurEyeSpdEAvg_40_2.pLocX = pLocX;
CurEyeSpdEAvg_40_2.pLocX_avg = pLocX_avg;
GroupData.KDESpdE_Avg = CurEyeSpdEAvg_40_2;

subplot(2,4,4)
ylim([-30,60])
yticks(-30:30:60)
xlim([0.5,3.5])
xticks([1 2 3])
xticklabels(CompGrpTitle(1:3))
% xlabel('Comparison')
ylabel('Rotations, deg')
set(gca,'Fontsize',13)

subplot(2,4,8)
ylim([-30,60])
yticks(-30:30:60)
xlim([3.5,6.5])
xticks([4 5 6])
xticklabels(CompGrpTitle(4:6))
% xlabels('Comparison')
ylabel('Rotations, deg')
set(gca,'Fontsize',13)

savefig(gcf,[ResultDir,'Cur_Eye_Spd_Circxcorr_r2z_Stat_All_PhaseComp_SigLoc_Summary_1','.fig']);
savebigPNG(gcf, [ResultDir,'Cur_Eye_Spd_Circxcorr_r2z_Stat_All_PhaseComp_SigLoc_Summary_1','.png']);
