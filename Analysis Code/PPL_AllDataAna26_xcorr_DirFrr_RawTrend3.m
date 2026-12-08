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

alpha = 0.1; % alpha = 0.05

% [c,lags] = xcorr(AmpErrAveY(I), AmpErrAveY(I), 'normalized');
%         stem(lagsX,c,'color',colorRGB(iCond,:))

% result direction:
% ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Aug17_26_AmpError_Phase_Fit/';
ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Aug26_26_More_Phase_Sta_Trend_Exam/';

%% 1. The Original Direction error, shuffle and Boots, check significancy

winSize = pi/4.5; %pi/6: 30°, pi/4: 45°
stepSize = pi/90; % pi/20: 9°, pi/90: 2°
%stepSize = pi/36; %stepSize = pi/20;
winRange = [0,2*pi];

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,854,712]);

    sbd = DataAll1(iSubj).sbd;
    DirErrTargSpdT_40_2 = sbd.DirErrTargSpdT_40_2;

    t = tiledlayout('flow');

    % in CW, the direction error needs to flip to compare with CW
    for iCond = CondIComp(1,:)
        nexttile
        hold on
        %%%%% plot the scatter of original data %%%%%
        XV = DirErrTargSpdT_40_2.XV{iCond};
        YV = DirErrTargSpdT_40_2.YV{iCond};
        scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

        %%%%% plot the bootstrap moving average %%%%%
        ReTime = 1000;
        XAve = DirErrTargSpdT_40_2.YBoots{iCond}.SampXAveAve;
        YAveBoots = DirErrTargSpdT_40_2.YBoots{iCond}.SampYAveAve;
        YAveBootsAll = DirErrTargSpdT_40_2.YBoots{iCond}.SampYAve;
        YAveUCI95Boots = DirErrTargSpdT_40_2.YBoots{iCond}.SampYUCI95Ave;
        YAveLCI95Boots = DirErrTargSpdT_40_2.YBoots{iCond}.SampYLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(XAve,YAveBoots,[YAveLCI95Boots;YAveUCI95Boots]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.7,'EdgeColor','none')

        %%%%% plot the Shuffle moving average
        YShuffS = F_ShuffTest1(XV',YV',ReTime,winSize,stepSize,winRange);
        YAveShuff = YShuffS.ShuffYAveAve;
        YAveShuffAll = YShuffS.ShuffYAve;
        YAveUCI95Shuff = YShuffS.ShuffYUCI95Ave;
        YAveLCI95Shuff = YShuffS.ShuffYLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl2,hp] = boundedline(XAve,YAveShuff,[YAveLCI95Shuff;YAveUCI95Shuff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.5,'EdgeColor','none')

        % % mark the data above or below chance level
        % % Above shuffle level
        % scatter(XAve(YAveBoots>(YAveUCI95Shuff+YAveShuff)),YAveBoots(YAveBoots>(YAveUCI95Shuff+YAveShuff)),'r.','LineWidth',10)
        % % Below shuffle level
        % scatter(XAve(YAveBoots<(YAveShuff-YAveLCI95Shuff)),YAveBoots(YAveBoots<(YAveShuff-YAveLCI95Shuff)),'r.','LineWidth',10)
        % try to use the more correct way to do this
        YAve_BootShuff_Diff = YAveBootsAll - YAveShuffAll;
        YAve_BootShuff_DiffLCI95 = prctile(YAve_BootShuff_Diff, 2.5);
        YAve_BootShuff_DiffUCI95 = prctile(YAve_BootShuff_Diff, 97.5);
        % Above chance level
        scatter(XAve(YAve_BootShuff_DiffLCI95>0),YAveBoots(YAve_BootShuff_DiffLCI95>0),'r.','LineWidth',10)
        % Below chance level
        scatter(XAve(YAve_BootShuff_DiffUCI95<0),YAveBoots(YAve_BootShuff_DiffUCI95<0),'r.','LineWidth',10)

        YShuffS.YAve_BootShuff_Diff = YAve_BootShuff_Diff;
        YShuffS.YAve_BootShuff_DiffLCI95 = YAve_BootShuff_DiffLCI95;
        YShuffS.YAve_BootShuff_DiffUCI95 = YAve_BootShuff_DiffUCI95;

        hold off

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim(ylimAngErrOri)
        yticks(deg2rad(-50:25:50))
        yticklabels(-50:25:50)

        title(LegText{iCond});
        if iCond == 1
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Dir Error, °')
        end
        set(gca,'Fontsize',16)

        % save data for each condition
        DirErrTargSpdT_40_2.YShuffS{iCond} = YShuffS;

    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.DirErrTargSpdT_40_2 = DirErrTargSpdT_40_2;
    %
    % % % save figure
    savefig(gcf,[ResultDir,'DirErr_Targ_Spd_40_2_Stat_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_40_2_Stat_',PartInfo.Names{iSubj},'.png'])
end

%% 2. The Original Direction error, Permutation, check significancy on all
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

t = tiledlayout('flow');

XAve = DataAll1(1).sbd.DirErrTargSpdT_40_2.XAve{1};
YBootsAllAve = GroupData.DirErrTargSpdTAvg_40_2.YBootsAllAve;
YBootsAllStd = GroupData.DirErrTargSpdTAvg_40_2.YBootsAllStd;
YShuffAllAve = zeros(height(DataAll1(1).sbd.DirErrTargSpdT_40_2),length(XAve));
YShuffAllStd = zeros(height(DataAll1(1).sbd.DirErrTargSpdT_40_2),length(XAve));

for iCond = CondIComp(1,1:end)
    nexttile
    % insert the data
    YBootsAll = zeros(SubjSize,length(XAve));
    YShuffAll = zeros(SubjSize,length(XAve));
    hold on

    %%%%% plot the individual direction error %%%%%
    for iSubj = 1:SubjSize
        DirErrTargSpdT_40_2 = DataAll1(iSubj).sbd.DirErrTargSpdT_40_2;
        YBootsAll(iSubj,:) = DirErrTargSpdT_40_2.YBoots{iCond}.SampYAveAve;
        % plot(XAve,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    end
    plot(repmat(XAve,height(YBootsAll),1)',YBootsAll','color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)

    %%%%% plot the average dir error %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(XAve,YBootsAllAve(iCond,:),YBootsAllStd(iCond,:));
    set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

    %%%%% get the individual direction shuffle
    for iSubj = 1:SubjSize
        DirErrTargSpdT_40_2 = DataAll1(iSubj).sbd.DirErrTargSpdT_40_2;
        YShuffAll(iSubj,:) = DirErrTargSpdT_40_2.YShuffS{iCond}.ShuffYAveAve;
        % plot(XAve,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    end
    YShuffAllAve(iCond,:) = circ_mean_nan(YShuffAll);
    YShuffAllStd(iCond,:) = circ_std_nan(YShuffAll);

    %%%%% plot the average shuffle dir error %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(XAve,YShuffAllAve(iCond,:),YShuffAllStd(iCond,:));
    set(hl1,'color','k','LineStyle','--','LineWidth',2.5);
    set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.4,'EdgeColor','none')

    %%%%% add the permutation test
    % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
    [clusters, p_values, ~, ~ ] = permutest(YBootsAll', YShuffAll','true', 0.05, 1000, 'true');
    F_CartPlotSigBar_Cluster(clusters, XAve, p_values, 0.05, deg2rad(35));
    hold off

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim(deg2rad([-40,40]))
    yticks(deg2rad(-40:20:40))
    yticklabels(-40:20:40)

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    if iCond == 1
        xlabel('Targ Dir at Sacc End, deg')
        ylabel('Dir Error, deg')
    end

    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)

    % GroupData.DirErrTargSpdTAvg_40_2.YBootsAll{iCond} = YBootsAll;
    % GroupData.DirErrTargSpdTAvg_40_2.YShuffAll{iCond} = YShuffAll;
    GroupData.DirErrTargSpdTAvg_40_2.clusters1{iCond} = clusters;
    GroupData.DirErrTargSpdTAvg_40_2.p_values1{iCond} = p_values;
end

% savefig(gcf,[ResultDir,'DirErr_Targ_Spd_AllCondi_40_2_Stat','.fig']);
% savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_AllCondi_40_2_Stat','.png']);

% GroupData.DirErrTargSpdTAvg_40_2.YShuffAllAve = YShuffAllAve;
% GroupData.DirErrTargSpdTAvg_40_2.YShuffAllStd = YShuffAllStd;

%% 3. the bootstrap and shuffling of circ_xcorr on direction error data, stationary and moving conditions

ReTime = 1000;
for iSubj = 1:SubjSize
    sbd = DataAll1(iSubj).sbd;
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);
    iSubFig = 0;

    % take the stationary condition
    XVsta = sbd.DirErrTargSpdT_40_2.XV{1};
    YVsta = sbd.DirErrTargSpdT_40_2.YV{1};
    XAvesta = sbd.DirErrTargSpdT_40_2.XAve{1};
    YAvesta = sbd.DirErrTargSpdT_40_2.YAve{1};
    YBootssta = sbd.DirErrTargSpdT_40_2.YBoots{1}.SampYAveAve;
    YBootsstaAll = sbd.DirErrTargSpdT_40_2.YBoots{1}.SampYAve;
    YShuffstaAll = sbd.DirErrTargSpdT_40_2.YShuffS{1}.ShuffYAve;

    for iCond = 2:4
        iSubFig = iSubFig+1;
        % take the moving condition data
        XV = sbd.DirErrTargSpdT_40_2.XV{iCond};
        YV = sbd.DirErrTargSpdT_40_2.YV{iCond};
        XAve = sbd.DirErrTargSpdT_40_2.XAve{iCond};
        YAve = sbd.DirErrTargSpdT_40_2.YAve{iCond};
        YBoots = sbd.DirErrTargSpdT_40_2.YBoots{iCond}.SampYAveAve;
        YBootsAll = sbd.DirErrTargSpdT_40_2.YBoots{iCond}.SampYAve;
        YShuffAll = sbd.DirErrTargSpdT_40_2.YShuffS{iCond}.ShuffYAve;

        %%%%% stationary and moving conditions %%%%%
        subplot(2,3,iSubFig)
        hold on
        xline(deg2rad([0,90,180,270,360]),'k--','LineWidth', 1)
        yline(0,'k--','LineWidth', 1)
        % plot the stationary condition
        scatter(XVsta, YVsta, 'MarkerFaceColor',colorRGB(1,:),'MarkerEdgeColor','none');
        % plot the moving condition
        scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

        % plot the stationary and moving bootstrap
        plot(XAvesta,YBootssta,'k--','LineWidth',2);
        plot(XAve,YBoots,'k-','LineWidth',2);
        hold off

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim(ylimDirErrOri)

        title(LegText{iCond},'FontWeight','normal');
        if iCond == 2 || iCond == 5
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Dir Error, °')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        subplot(2,3,iSubFig+3);
        hold on
        XzBoots = F_BootSCircXCorr(XAve, YBootsAll, YBootsstaAll, YBootsAll, YShuffstaAll, ReTime);
        % XrBoots = sbd.DirErrTargSpdT_40_2.XrBoots{iCond};

        % [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI95Diff]');
        [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI90Diff]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

        % [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI95Diff]');
        [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI90Diff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')


        lagsX = sbd.DirErrTargSpdT_40_2.lagsX_Avg{iCond};
        % lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
        % lagsX = [-fliplr(lagsX),0,lagsX];
        % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
        % [r, ~, ~] = circxcorr(YBoots, YBootssta, length(XAve)-1, 'loop');
        % % [r,~] = cxcorr(YBootsDeMean,YBootsstaDeMean);
        % r = sbd.DirErrTargSpdT_40_2.r_Avg{iCond};
        % scatter(lagsX,r,50,colorRGB2(iCond,:),'MarkerFaceColor','none','LineWidth',0.3)

        uistack(hl1, 'top')

        % mark the significancy
        % pmask = XzBoots.zDiffLCI95 >=0 | XzBoots.zDiffUCI95 <=0; % sig ==1, non sig ==0
        % mark the significancy where 0.1 is significant
        pmask = XzBoots.zDiffLCI90 >=0 | XzBoots.zDiffUCI90 <=0; % sig ==1, non sig ==0
        pmask = ~pmask;
        % pmask = sbd.DirErrTargSpdT_40_2.pmask{iCond};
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
        if iCond == 2 || iCond == 5
            xlabel('Phase Shift')
            % ylabel('r, normalized xcorr')
            ylabel('z, cxcorr')
        end
        set(gca,'Fontsize',16)
        %
        % save the data into sbd.DirErrTargSpdT_40_2

        sbd.DirErrTargSpdT_40_2.XzBoots_M2S{iCond} = XzBoots;
        sbd.DirErrTargSpdT_40_2.zpmask_M2S_90{iCond} = pmask; % CI at 90 % instead of 95
        sbd.DirErrTargSpdT_40_2.zlagsX_Avg_M2S_90{iCond} = lagsX;
        % sbd.DirErrTargSpdT_40_2.zpmask_M2S{iCond} = pmask;
        % sbd.DirErrTargSpdT_40_2.zlagsX_Avg_M2S{iCond} = lagsX;
        % sbd.DirErrTargSpdT_40_2.zmaxs_M2S{iCond} = zmaxs;
        % sbd.DirErrTargSpdT_40_2.zLocs_M2S{iCond} = Locs;
        % sbd.DirErrTargSpdT_40_2.zlagsXmaxs_M2S{iCond} = lagsXmaxs;
        % sbd.DirErrTargSpdT_40_2.zmax_M2S(iCond) = zmax;
        % sbd.DirErrTargSpdT_40_2.zlagsXmax_M2S(iCond) = zlagsXmax;
        % sbd.DirErrTargSpdT_40_2.zLocMax_M2S(iCond) = zLocMax;
        % sbd.DirErrTargSpdT_40_2.zpmax_M2S(iCond) = zpmax;

    end
    sgtitle(PartInfo.Names{iSubj})
    %
    DataAll1(iSubj).sbd.DirErrTargSpdT_40_2 = sbd.DirErrTargSpdT_40_2;
    % % save this figure: phase shift from
    savefig(gcf,[ResultDir,'DirErr_Targ_Spd_Circxcorr_r2z_Stat_90_',PartInfo.Names{iSubj},'_1.fig']);
    savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_Circxcorr_r2z_Stat_90_',PartInfo.Names{iSubj},'_1.png'])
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
        XV1 = sbd.DirErrTargSpdT_40_2.XV{iCond1};
        YV1 = sbd.DirErrTargSpdT_40_2.YV{iCond1};
        XAve1 = sbd.DirErrTargSpdT_40_2.XAve{iCond1};
        YAve1 = sbd.DirErrTargSpdT_40_2.YAve{iCond1};
        YBoots1 = sbd.DirErrTargSpdT_40_2.YBoots{iCond1}.SampYAveAve;
        YBootsAll1 = sbd.DirErrTargSpdT_40_2.YBoots{iCond1}.SampYAve;
        YShuffAll1 = sbd.DirErrTargSpdT_40_2.YShuffS{iCond1}.ShuffYAve;
        % take the moving condition data 2
        XV2 = sbd.DirErrTargSpdT_40_2.XV{iCond2};
        YV2 = sbd.DirErrTargSpdT_40_2.YV{iCond2};
        XAve2 = sbd.DirErrTargSpdT_40_2.XAve{iCond2};
        YAve2 = sbd.DirErrTargSpdT_40_2.YAve{iCond2};
        YBoots2 = sbd.DirErrTargSpdT_40_2.YBoots{iCond2}.SampYAveAve;
        YBootsAll2 = sbd.DirErrTargSpdT_40_2.YBoots{iCond2}.SampYAve;
        YShuffAll2 = sbd.DirErrTargSpdT_40_2.YShuffS{iCond2}.ShuffYAve;

        %%%%% stationary and moving conditions %%%%%
        subplot(2,3,iComp)
        hold on
        xline(deg2rad([0,90,180,270,360]),'k--','LineWidth', 1)
        yline(0,'k--','LineWidth', 1)
        % plot the moving condition 2
        scatter(XV2, YV2, 'MarkerFaceColor',colorRGB1(iCond2,:),'MarkerEdgeColor','none','MarkerFaceAlpha',0.6);
        % plot the moving condition 1
        scatter(XV1, YV1, 'MarkerFaceColor',colorRGB1(iCond1,:),'MarkerEdgeColor','none','MarkerFaceAlpha',0.6);

        % plot the stationary and moving bootstrap
        plot(XAve2,YBoots2,'Color',colorRGB2(iCond2,:),'LineWidth',2);
        plot(XAve1,YBoots1,'Color',colorRGB2(iCond1,:),'LineWidth',2);
        hold off

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim(ylimDirErrOri)

        title(CompGrpTt{iComp},'FontWeight','normal');
        if iComp == 1
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Dir Error, °')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        subplot(2,3,iComp+3);
        hold on
        XzBoots = F_BootSCircXCorr(XAve1, YBootsAll1, YBootsAll2, YBootsAll1, YShuffAll2, ReTime);
        % XzBoots = sbd.DirErrTargSpdT_40_2.XrBoots_M2M{iComp};

        [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI90Diff]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB(iCond1,:),'FaceAlpha',0.6,'EdgeColor','none')

        [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI90Diff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

        lagsX = sbd.DirErrTargSpdT_40_2.lagsX_Avg_M2M{iComp};
        % % lagsX = cumsum(XAve1(2:end) - XAve1(1:end-1));
        % % lagsX = [-fliplr(lagsX),0,lagsX];
        % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
        % [r, ~, ~] = circxcorr(YBoots1, YBoots2, length(XAve1)-1, 'loop');
        % % [r,~] = cxcorr(YBootsDeMean,YBootsstaDeMean);
        % r = sbd.DirErrTargSpdT_40_2.r_Avg_M2M{iComp};
        % scatter(lagsX,r,50,colorRGB2(iCond1,:),'MarkerFaceColor','none','LineWidth',0.3)

        uistack(hl1, 'top')

        % % mark the significancy
        pmask = XzBoots.zDiffLCI90 >=0 | XzBoots.zDiffUCI90 <=0; % sig ==1, non sig ==0
        pmask = ~pmask;
        % pmask = sbd.DirErrTargSpdT_40_2.pmask_M2M{iComp};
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
            xlabel('Phase Shift')
            % ylabel('r, normalized xcorr')
            ylabel('z, cxcorr')
        end
        set(gca,'Fontsize',16)
        %
        % save the data into sbd.DirErrTargSpdT_40_2
        %
        % sbd.DirErrTargSpdT_40_2.CompGrp{iComp} = CompGrp;
        % sbd.DirErrTargSpdT_40_2.XrBoots_M2M{iComp} = XrBoots;
        % sbd.DirErrTargSpdT_40_2.pmask_M2M{iComp} = pmask;
        % sbd.DirErrTargSpdT_40_2.lagsX_Avg_M2M{iComp} = lagsX;
        % sbd.DirErrTargSpdT_40_2.r_Avg_M2M{iComp} = r;
        % sbd.DirErrTargSpdT_40_2.rmaxs_M2M{iComp} = zmaxs;
        % sbd.DirErrTargSpdT_40_2.Locs_M2M{iComp} = Locs;
        % sbd.DirErrTargSpdT_40_2.lagsXmaxs_M2M{iComp} = lagsXmaxs;
        % sbd.DirErrTargSpdT_40_2.rmax_M2M(iComp) = zmax;
        % sbd.DirErrTargSpdT_40_2.lagsXmax_M2M(iComp) = lagsXmax;
        % sbd.DirErrTargSpdT_40_2.LocMax_M2M(iComp) = LocMax;
        % sbd.DirErrTargSpdT_40_2.pmax_M2M(iComp) = pmax;
        sbd.DirErrTargSpdT_40_2.XzBoots_M2M{iComp} = XzBoots;
        sbd.DirErrTargSpdT_40_2.zpmask_M2M_90{iComp} = pmask;
        % sbd.DirErrTargSpdT_40_2.zpmask_M2M{iComp} = pmask;
        % sbd.DirErrTargSpdT_40_2.zlagsX_Avg_M2M{iComp} = lagsX;
        % sbd.DirErrTargSpdT_40_2.zmaxs_M2M{iComp} = zmaxs;
        % sbd.DirErrTargSpdT_40_2.zLocs_M2M{iComp} = Locs;
        % sbd.DirErrTargSpdT_40_2.zlagsXmaxs_M2M{iComp} = lagsXmaxs;
        % sbd.DirErrTargSpdT_40_2.zmax_M2M(iComp) = zmax;
        % sbd.DirErrTargSpdT_40_2.zlagsXmax_M2M(iComp) = zlagsXmax;
        % sbd.DirErrTargSpdT_40_2.zLocMax_M2M(iComp) = zLocMax;
        % sbd.DirErrTargSpdT_40_2.zpmax_M2M(iComp) = zpmax;

    end
    sgtitle(PartInfo.Names{iSubj})
    %
    DataAll1(iSubj).sbd.DirErrTargSpdT_40_2 = sbd.DirErrTargSpdT_40_2;
    % % save this figure: phase shift from
    savefig(gcf,[ResultDir,'DirErr_Targ_Spd_Circxcorr_r2z_Stat_90_M2M_',PartInfo.Names{iSubj},'_1.fig']);
    savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_Circxcorr_r2z_Stat_90_M2M_',PartInfo.Names{iSubj},'_1.png'])
end

%% 5. the ppl level of R value observation and chance on direction error, stationary to moving
iCond = 0;
ReTime = 1000;

% % take all the bootstrap pool and shuffle pool from each subj
% YBootsPoolAll = cell(4,1);
% YShuffPoolAll = cell(4,1);
% for iSubj = 1:SubjSize
%     DirErrTargSpdT_40_2 = DataAll1(iSubj).sbd.DirErrTargSpdT_40_2;
%     for iCond = CondIComp(1,:)
%         YBootsPoolAll{iCond}{iSubj} = DirErrTargSpdT_40_2.YBoots{iCond}.SampYAve;
%         YShuffPoolAll{iCond}{iSubj} = DirErrTargSpdT_40_2.YShuffS{iCond}.ShuffYAve;
%     end
% end
% GroupData.DirErrTargSpdTAvg_40_2.YBootsPoolAll = YBootsPoolAll;
% GroupData.DirErrTargSpdTAvg_40_2.YShuffPoolAll = YShuffPoolAll;

XAve = GroupData.DirErrTargSpdTAvg_40_2.XAve;
YBootsPoolAll = GroupData.DirErrTargSpdTAvg_40_2.YBootsPoolAll;
YShuffPoolAll = GroupData.DirErrTargSpdTAvg_40_2.YShuffPoolAll;
YBootsAllAve = GroupData.DirErrTargSpdTAvg_40_2.YBootsAllAve;
YBootsAllStd = GroupData.DirErrTargSpdTAvg_40_2.YBootsAllStd;
YShuffAllAve = GroupData.DirErrTargSpdTAvg_40_2.YShuffAllAve;
YShuffAllStd = GroupData.DirErrTargSpdTAvg_40_2.YShuffAllStd;

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);
iSubFig = 0;

YBootsAllAveSta = YBootsAllAve(1,:);
YBootsAllStdSta = YBootsAllStd(1,:);
YShuffAllAveSta = YShuffAllAve(1,:);
YShuffAllStdSta = YShuffAllStd(1,:);

for iCond = CondIComp(1,2:end)
    iSubFig = iSubFig+1;

    %%%%% plot the average dir error %%%%%
    subplot(2,3,iSubFig)
    hold on
    % use boundedline to plot which can also skip the nan point
    % plot stationary condition
    [hl1,hp] = boundedline(XAve,YBootsAllAveSta,YBootsAllStdSta);
    set(hl1,'color',colorRGB2(1,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB2(1,:),'FaceAlpha',0.3,'EdgeColor','none')

    [hl2,hp] = boundedline(XAve,YBootsAllAve(iCond,:),YBootsAllStd(iCond,:));
    set(hl2,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim(deg2rad([-40,40]))
    yticks(deg2rad(-40:20:40))
    yticklabels(-40:20:40)

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    legend([hl1,hl2],{SpdName{1},SpdName{iCond}},'Box','Off','AutoUpdate','off','FontSize',15)

    title(SpdName{iCond},'FontWeight','normal');
    if iCond == 2 || iCond == 5
        xlabel('Targ Direction at Sacc End, °')
        ylabel('Sacc Dir Error, °')
    end
    set(gca,'Fontsize',16)

    %%%%% xcorr normalized one %%%%%
    % have to remove the nan ones
    subplot(2,3,iSubFig+3);
    hold on
    XzBoots = F_BootSCircXCorrPPL(XAve,YBootsPoolAll{iCond}, YBootsPoolAll{1},...
        YBootsPoolAll{iCond}, YShuffPoolAll{1}, ReTime);
    % XzBoots = GroupData.DirErrTargSpdTAvg_40_2.XrBootsM2S{iCond};

    [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI90Diff]');
    set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
    set(hp,'FaceColor',colorRGB(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

    [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI90Diff]');
    set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
    set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

    % lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
    % lagsX = [-fliplr(lagsX),0,lagsX];
    %
    % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
    % [r, p, ~] = circxcorr(YBootsAllAve(iCond,:), YBootsAllAveSta, length(XAve)-1, 'loop');
    lagsX = GroupData.DirErrTargSpdTAvg_40_2.lagsXM2S{iCond};
    % r = GroupData.DirErrTargSpdTAvg_40_2.r_AvgM2S{iCond};

    % scatter(lagsX,r,50,colorRGB2(iCond,:),'MarkerFaceColor','none','LineWidth',0.3)

    uistack(hl1, 'top')

    % % mark the significancy
    % pmask = XrBoots.rDiffLCI95 >=0 | XrBoots.rDiffUCI95 <=0; % sig ==1, non sig ==0
    % pmask = ~pmask;
    pmask = XzBoots.zDiffLCI90 >=0 | XzBoots.zDiffUCI90 <=0; % sig ==1, non sig ==0
    pmask = ~pmask;
    % pmask = GroupData.DirErrTargSpdTAvg_40_2.pmaskM2S{iCond};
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

    % GroupData.DirErrTargSpdTAvg_40_2.XrBootsM2S{iCond} = XrBoots;
    % GroupData.DirErrTargSpdTAvg_40_2.pmaskM2S{iCond} = pmask;
    % GroupData.DirErrTargSpdTAvg_40_2.lagsXM2S{iCond} = lagsX;
    % GroupData.DirErrTargSpdTAvg_40_2.r_AvgM2S{iCond} = r;
    GroupData.DirErrTargSpdTAvg_40_2.XzBoots_M2S{iCond} = XzBoots;
    GroupData.DirErrTargSpdTAvg_40_2.zpmask_M2S_90{iCond} = pmask;
    % GroupData.DirErrTargSpdTAvg_40_2.zpmask_M2S{iCond} = pmask;
    % GroupData.DirErrTargSpdTAvg_40_2.zmaxs_M2S{iCond} = zmaxs;
    % GroupData.DirErrTargSpdTAvg_40_2.zLocs_M2S{iCond} = Locs;
    % GroupData.DirErrTargSpdTAvg_40_2.zlagsXmaxs_M2S{iCond} = lagsXmaxs;
    % GroupData.DirErrTargSpdTAvg_40_2.zmax_M2S(iCond) = zmax;
    % GroupData.DirErrTargSpdTAvg_40_2.zlagsXmax_M2S(iCond) = zlagsXmax;
    % GroupData.DirErrTargSpdTAvg_40_2.zLocMax_M2S(iCond) = zLocMax;
    % GroupData.DirErrTargSpdTAvg_40_2.zpmax_M2S(iCond) = zpmax;

end
savefig(gcf,[ResultDir,'DirErr_Targ_Spd_Circxcorr_All_r2z_Stat_90_1','.fig']);
savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_Circxcorr_All_r2z_Stat_90_1','.png']);

%% 6. the ppl level of R value observation and chance on direction error, moving to moving
ReTime = 1000;
CompGrp = [3,2;4,2;4,3]; %30 with 15, 45 with 15, 45 with 30

XAve = GroupData.DirErrTargSpdTAvg_40_2.XAve;
YBootsPoolAll = GroupData.DirErrTargSpdTAvg_40_2.YBootsPoolAll;
YShuffPoolAll = GroupData.DirErrTargSpdTAvg_40_2.YShuffPoolAll;
YBootsAllAve = GroupData.DirErrTargSpdTAvg_40_2.YBootsAllAve;
YBootsAllStd = GroupData.DirErrTargSpdTAvg_40_2.YBootsAllStd;
YShuffAllAve = GroupData.DirErrTargSpdTAvg_40_2.YShuffAllAve;
YShuffAllStd = GroupData.DirErrTargSpdTAvg_40_2.YShuffAllStd;

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);

for iComp = 1:3 % length of compgrp
    iCond1 = CompGrp(iComp,1); iCond2 = CompGrp(iComp,2);

    % take moving grp 1
    YBootsPoolAll1 = YBootsPoolAll{iCond1};
    YShuffPoolAll1 = YShuffPoolAll{iCond1};
    YBootsAllAve1 = YBootsAllAve(iCond1,:);
    YBootsAllStd1 = YBootsAllStd(iCond1,:);
    YShuffAllAve1 = YShuffAllAve(iCond1,:);
    YShuffAllStd1 = YShuffAllStd(iCond1,:);

    % take moving grp 2
    YBootsPoolAll2 = YBootsPoolAll{iCond2};
    YShuffPoolAll2 = YShuffPoolAll{iCond2};
    YBootsAllAve2 = YBootsAllAve(iCond2,:);
    YBootsAllStd2 = YBootsAllStd(iCond2,:);
    YShuffAllAve2 = YShuffAllAve(iCond2,:);
    YShuffAllStd2 = YShuffAllStd(iCond2,:);

    %%%%% plot the average dir error %%%%%
    subplot(2,3,iComp)
    hold on
    % use boundedline to plot which can also skip the nan point
    % plot stationary condition
    [hl1,hp] = boundedline(XAve,YBootsAllAve1,YBootsAllStd1);
    set(hl1,'Color',colorRGB2(iCond1,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB1(iCond1,:),'FaceAlpha',0.5,'EdgeColor','none')

    [hl2,hp] = boundedline(XAve,YBootsAllAve2,YBootsAllStd2);
    set(hl2,'color',colorRGB2(iCond2,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB1(iCond2,:),'FaceAlpha',0.5,'EdgeColor','none')
    uistack(hl1, 'top')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim(deg2rad([-40,40]))
    yticks(deg2rad(-40:20:40))
    yticklabels(-40:20:40)

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    legend([hl1,hl2],{SpdName{iCond1},SpdName{iCond2}},'Box','Off','AutoUpdate','off','FontSize',15)

    title(CompGrpTt{iComp},'FontWeight','normal');
    if iComp == 1
        xlabel('Targ Direction at Sacc End, °')
        ylabel('Sacc Dir Error, °')
    end
    set(gca,'Fontsize',16)

    %%%%% xcorr normalized one %%%%%
    % have to remove the nan ones
    subplot(2,3,iComp+3);
    hold on
    XzBoots = F_BootSCircXCorrPPL(XAve,YBootsPoolAll1, YBootsPoolAll2, YBootsPoolAll1, YShuffPoolAll2, ReTime);

    % XzBoots = GroupData.DirErrTargSpdTAvg_40_2.XrBootsM2M{iComp};

    [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI90Diff]');
    set(hl1,'color','k','LineStyle','-','LineWidth',1);
    set(hp,'FaceColor',colorRGB(iCond1,:),'FaceAlpha',0.6,'EdgeColor','none')

    [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI90Diff]');
    set(hl2,'color','k','LineStyle','--','LineWidth',1);
    set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

    % lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
    % lagsX = [-fliplr(lagsX),0,lagsX];
    % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
    % [r, ~, ~] = circxcorr(YBootsAllAve1, YBootsAllAve2, length(XAve)-1, 'loop');
    % % scatter(lagsX,r,50,colorRGB2(iCond1,:),'MarkerFaceColor','none','LineWidth',0.3)
    lagsX = GroupData.DirErrTargSpdTAvg_40_2.lagsXM2M{iComp};
    % r = GroupData.DirErrTargSpdTAzvg_40_2.r_AvgM2M{iComp};

    uistack(hl1, 'top')

    % % mark the significancy
    % pmask = XrBoots.rDiffLCI95 >=0 | XrBoots.rDiffUCI95 <=0; % sig ==1, non sig ==0
    % pmask = ~pmask;
    pmask = XzBoots.zDiffLCI90 >=0 | XzBoots.zDiffUCI90 <=0; % sig ==1, non sig ==0
    pmask = ~pmask;
    % pmask = GroupData.DirErrTargSpdTAvg_40_2.pmaskM2M{iComp};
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
        xlabel('Phase Shift')
        ylabel('z, cxcorr')
    end
    set(gca,'Fontsize',16)
    hold off

    % GroupData.DirErrTargSpdTAvg_40_2.CompGrp{iComp} = CompGrp;
    % GroupData.DirErrTargSpdTAvg_40_2.XrBootsM2M{iComp} = XrBoots;
    % GroupData.DirErrTargSpdTAvg_40_2.pmaskM2M{iComp} = pmask;
    % GroupData.DirErrTargSpdTAvg_40_2.lagsXM2M{iComp} = lagsX;
    % GroupData.DirErrTargSpdTAvg_40_2.r_AvgM2M{iComp} = r;
    GroupData.DirErrTargSpdTAvg_40_2.XzBoots_M2M{iComp} = XzBoots;
    GroupData.DirErrTargSpdTAvg_40_2.zpmask_M2M_90{iComp} = pmask;
    % GroupData.DirErrTargSpdTAvg_40_2.zpmask_M2M{iComp} = pmask;
    % GroupData.DirErrTargSpdTAvg_40_2.zmaxs_M2M{iComp} = zmaxs;
    % GroupData.DirErrTargSpdTAvg_40_2.zLocs_M2M{iComp} = Locs;
    % GroupData.DirErrTargSpdTAvg_40_2.zlagsXmaxs_M2M{iComp} = lagsXmaxs;
    % GroupData.DirErrTargSpdTAvg_40_2.zmax_M2M(iComp) = zmax;
    % GroupData.DirErrTargSpdTAvg_40_2.zlagsXmax_M2M(iComp) = zlagsXmax;
    % GroupData.DirErrTargSpdTAvg_40_2.zLocMax_M2M(iComp) = zLocMax;
    % GroupData.DirErrTargSpdTAvg_40_2.zpmax_M2M(iComp) = zpmax;

end
savefig(gcf,[ResultDir,'DirErr_Targ_Spd_Circxcorr_All_r2z_Stat_90_M2M_1','.fig']);
savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_Circxcorr_All_r2z_Stat_90_M2M_1','.png']);

%% 7. summary the significant locations (pmask location) for dir error
iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,62,992,810]);

DirErrTargSpdTAvg_40_2 = GroupData.DirErrTargSpdTAvg_40_2;
Circ_Corr_CompGrp = DirErrTargSpdTAvg_40_2.Circ_Corr_CompGrp;
% define color
% colorData = colorRGB(Circ_Corr_CompGrp(:,1),:); % normal
% colorData1 = colorRGB1(Circ_Corr_CompGrp(:,1),:); % light
colorData2 = colorRGB2(Circ_Corr_CompGrp(:,1),:); % Dark
CompGrpTitle = {'15 to Sta','30 to Sta','45 to Sta','30 to 15','45 to 15','45 to 30'};

% Define subplots order
suborder = [1 2 3 5 6 7 4 8];

lagsX = rad2deg(DirErrTargSpdTAvg_40_2.lagsXM2M{1});
zpmask_M2SAvg = DirErrTargSpdTAvg_40_2.zpmask_M2S(2:end);
zpmask_M2MAvg = DirErrTargSpdTAvg_40_2.zpmask_M2M(1:end);
zpmaskAvg = [zpmask_M2SAvg, zpmask_M2MAvg];
zpmaskAvg_zPst = cell(size(zpmaskAvg));

z_M2SAvg = cell(1,3); z_M2MAvg = cell(1,3);
for iCond = 2:4
    % take the stationary condition z value first
    z_M2SAvg{iCond-1} = DirErrTargSpdTAvg_40_2.XzBoots_M2S{iCond}.zBootsAvg;
    % then take the moving conditions
    z_M2MAvg{iCond-1} = DirErrTargSpdTAvg_40_2.XzBoots_M2M{iCond-1}.zBootsAvg;
end
z_Avg = [z_M2SAvg,z_M2MAvg];

% save all single subject data...
zpmask_All = cell(1,length(Circ_Corr_CompGrp));
zAll_All = cell(1,length(Circ_Corr_CompGrp));
zShuffAll_All = cell(1,length(Circ_Corr_CompGrp));
zpmask_zPst_All = cell(1,length(Circ_Corr_CompGrp));

for iSubj = 1:SubjSize
    DirErrTargSpdT_40_2 = DataAll1(iSubj).sbd.DirErrTargSpdT_40_2;
    zpmask_M2S = DirErrTargSpdT_40_2.zpmask_M2S(2:end);
    zpmask_M2M = DirErrTargSpdT_40_2.zpmask_M2M(1:end-1);
    zpmask = [zpmask_M2S;zpmask_M2M];

    z_M2S = cell(1,3); z_M2M = cell(1,3);
    % also need to save the shuffle results
    zShuff_M2S = cell(1,3); zShuff_M2M = cell(1,3);
    for iCond = 1:3
        % take the stationary condition z value first
        z_M2S{iCond} = DirErrTargSpdT_40_2.XzBoots_M2S{iCond+1}.zBootsAvg;
        zShuff_M2S{iCond} = DirErrTargSpdT_40_2.XzBoots_M2S{iCond+1}.zShuffAvg;
        % then take the moving conditions
        z_M2M{iCond} = DirErrTargSpdT_40_2.XzBoots_M2M{iCond}.zBootsAvg;
        zShuff_M2M{iCond} = DirErrTargSpdT_40_2.XzBoots_M2M{iCond}.zShuffAvg;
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
    % DirErrTargSpdT_40_2.zpmask = zpmask;
    % DirErrTargSpdT_40_2.zAll = zAll;
    % DirErrTargSpdT_40_2.zpmask_zPst = zpmask_zPst;
    % DataAll1(iSubj).sbd.DirErrTargSpdT_40_2 = DirErrTargSpdT_40_2;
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
DirErrTargSpdTAvg_40_2.zpmask_All = zpmask_All;
DirErrTargSpdTAvg_40_2.zAll_All = zAll_All;
DirErrTargSpdTAvg_40_2.zShuffAll_All = zShuffAll_All;
DirErrTargSpdTAvg_40_2.zpmask_zPst_All = zpmask_zPst_All;
DirErrTargSpdTAvg_40_2.zpmaskAvg = zpmaskAvg;
DirErrTargSpdTAvg_40_2.z_Avg = z_Avg;
DirErrTargSpdTAvg_40_2.zpmask_zPst = zpmaskAvg_zPst;
DirErrTargSpdTAvg_40_2.pLocX = pLocX;
DirErrTargSpdTAvg_40_2.pLocX_avg = pLocX_avg;
GroupData.DirErrTargSpdTAvg_40_2 = DirErrTargSpdTAvg_40_2;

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

savefig(gcf,[ResultDir,'DirErr_Targ_Spd_Circxcorr_r2z_Stat_All_PhaseComp_SigLoc_Summary_1','.fig']);
savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_Circxcorr_r2z_Stat_All_PhaseComp_SigLoc_Summary_1','.png']);

%% 8. permutation test on zvalues for direction error, just to see
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

t = tiledlayout('flow');

DirErrTargSpdTAvg_40_2 = GroupData.DirErrTargSpdTAvg_40_2;

Circ_Corr_CompGrp = DirErrTargSpdTAvg_40_2.Circ_Corr_CompGrp;
colorData = colorRGB(Circ_Corr_CompGrp(:,1),:); % normal
colorData1 = colorRGB1(Circ_Corr_CompGrp(:,1),:); % light
colorData2 = colorRGB2(Circ_Corr_CompGrp(:,1),:); % Dark

lagsX = rad2deg(DirErrTargSpdTAvg_40_2.lagsXM2M{1});
zAll_All = DirErrTargSpdTAvg_40_2.zAll_All;
zShuffAll_All = DirErrTargSpdTAvg_40_2.zShuffAll_All;

for iComp = 1:length(Circ_Corr_CompGrp)
    nexttile
    % insert the data
    zAll_All1 = zAll_All{iComp};
    zShuffAll_All1 = zShuffAll_All{iComp};
    % get the avg of boots and shuffle
    zAll_All1Avg = mean(zAll_All1);
    zAll_All1Std = std(zAll_All1);
    zShuffAll_All1Avg = mean(zShuffAll_All1);
    zShuffAll_All1Std = std(zShuffAll_All1);

    hold on

    plot(repmat(lagsX,SubjSize,1)',zAll_All1','color',colorData1(iComp,:),'LineStyle','-','LineWidth',1)

    %%%%% plot the average dir error %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(lagsX,zAll_All1Avg,zAll_All1Std);
    set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
    set(hp,'FaceColor',colorData2(iComp,:),'FaceAlpha',0.6,'EdgeColor','none')

    plot(lagsX,DirErrTargSpdTAvg_40_2.z_Avg{iComp},'k:','LineWidth',2.5)

    %%%%% plot the average shuffle dir error %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(lagsX,zShuffAll_All1Avg,zShuffAll_All1Std);
    set(hl1,'color','k','LineStyle','--','LineWidth',2.5);
    set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.4,'EdgeColor','none')

    %%%%% add the permutation test
    % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
    [clusters, p_values, ~, ~ ] = permutest(zAll_All1', zShuffAll_All1','true', 0.05, 1000, 'true');
    F_CartPlotSigBar_Cluster(clusters, lagsX, p_values, 0.05, 2);
    hold off

    xlim([-360,360])
    xticks(-360:90:360)
    xline(-360:90:360,'LineWidth',1,'LineStyle',':');

    ylim([-2.5,2.5])

    yline(0,'k:','LineWidth', 1.5)
    hold off

    if iComp == 1
        xlabel('Rotations, deg')
        ylabel('z value')
    end

    title(LegText{iComp},'FontWeight','normal')
    set(gca,'FontSize',16)

    % GroupData.DirErrTargSpdTAvg_40_2.YBootsAll{iCond} = YBootsAll;
    % GroupData.DirErrTargSpdTAvg_40_2.YShuffAll{iCond} = YShuffAll;
    % GroupData.DirErrTargSpdTAvg_40_2.clusters1{iComp} = clusters;
    % GroupData.DirErrTargSpdTAvg_40_2.p_values1{iComp} = p_values;
end

% savefig(gcf,[ResultDir,'DirErr_Targ_Spd_AllCondi_40_2_Stat','.fig']);
% savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_AllCondi_40_2_Stat','.png']);

% GroupData.DirErrTargSpdTAvg_40_2.YShuffAllAve = YShuffAllAve;
% GroupData.DirErrTargSpdTAvg_40_2.YShuffAllStd = YShuffAllStd;

%% %%%%%%%%%%%%%%%%%% Start from here amp error!! %%%%%%%%%%%%%%%%%%%%%%%
%% 9. The Original amplitude error, shuffle and Boots, check significancy

winSize = pi/4.5; %pi/6: 30°, pi/4: 45°
stepSize = pi/90; % pi/20: 9°, pi/90: 2°
%stepSize = pi/36; %stepSize = pi/20;
winRange = [0,2*pi];

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,854,712]);

    sbd = DataAll1(iSubj).sbd;
    AmpErrTargSpdT_40_2 = sbd.AmpErrTargSpdT_40_2;

    t = tiledlayout('flow');

    % in CW, the direction error needs to flip to compare with CW
    for iCond = CondIComp(1,:)
        nexttile
        hold on
        %%%%% plot the scatter of original data %%%%%
        XV = AmpErrTargSpdT_40_2.XV{iCond};
        YV = AmpErrTargSpdT_40_2.YV{iCond};
        scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

        %%%%% plot the bootstrap moving average %%%%%
        ReTime = 1000;
        XAve = AmpErrTargSpdT_40_2.YBoots{iCond}.SampXAveAve;
        YAveBoots = AmpErrTargSpdT_40_2.YBoots{iCond}.SampYAveAve;
        YAveBootsAll = AmpErrTargSpdT_40_2.YBoots{iCond}.SampYAve;
        YAveUCI95Boots = AmpErrTargSpdT_40_2.YBoots{iCond}.SampYUCI95Ave;
        YAveLCI95Boots = AmpErrTargSpdT_40_2.YBoots{iCond}.SampYLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(XAve,YAveBoots,[YAveLCI95Boots;YAveUCI95Boots]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.7,'EdgeColor','none')

        %%%%% plot the Shuffle moving average
        YShuffS = F_ShuffTest2(XV',YV',ReTime,winSize,stepSize,winRange);
        YAveShuff = YShuffS.ShuffYAveAve;
        YAveShuffAll = YShuffS.ShuffYAve;
        YAveUCI95Shuff = YShuffS.ShuffYUCI95Ave;
        YAveLCI95Shuff = YShuffS.ShuffYLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl2,hp] = boundedline(XAve,YAveShuff,[YAveLCI95Shuff;YAveUCI95Shuff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.5,'EdgeColor','none')

        % % mark the data above or below chance level
        % % Above shuffle level
        % scatter(XAve(YAveBoots>(YAveUCI95Shuff+YAveShuff)),YAveBoots(YAveBoots>(YAveUCI95Shuff+YAveShuff)),'r.','LineWidth',10)
        % % Below shuffle level
        % scatter(XAve(YAveBoots<(YAveShuff-YAveLCI95Shuff)),YAveBoots(YAveBoots<(YAveShuff-YAveLCI95Shuff)),'r.','LineWidth',10)
        % try to use the more correct way to do this
        YAve_BootShuff_Diff = YAveBootsAll - YAveShuffAll;
        YAve_BootShuff_DiffLCI95 = prctile(YAve_BootShuff_Diff, 2.5);
        YAve_BootShuff_DiffUCI95 = prctile(YAve_BootShuff_Diff, 97.5);
        % Above chance level
        scatter(XAve(YAve_BootShuff_DiffLCI95>0),YAveBoots(YAve_BootShuff_DiffLCI95>0),'r.','LineWidth',10)
        % Below chance level
        scatter(XAve(YAve_BootShuff_DiffUCI95<0),YAveBoots(YAve_BootShuff_DiffUCI95<0),'r.','LineWidth',10)

        YShuffS.YAve_BootShuff_Diff = YAve_BootShuff_Diff;
        YShuffS.YAve_BootShuff_DiffLCI95 = YAve_BootShuff_DiffLCI95;
        YShuffS.YAve_BootShuff_DiffUCI95 = YAve_BootShuff_DiffUCI95;

        hold off

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim(ylimAmpErrOri)

        title(LegText{iCond});
        if iCond == 1
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Amp Dir Error, °')
        end
        set(gca,'Fontsize',16)

        % save data for each condition
        AmpErrTargSpdT_40_2.YShuffS{iCond} = YShuffS;

    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2 = AmpErrTargSpdT_40_2;
    %
    % % % save figure
    savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_40_2_Stat_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_40_2_Stat_',PartInfo.Names{iSubj},'.png'])
end

%% 10. The Original Amplitude error, Permutation, check significancy on all
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

t = tiledlayout('flow');

XAve = DataAll1(1).sbd.AmpErrTargSpdT_40_2.XAve{1};
YBootsAllAve = GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllAve;
YBootsAllStd = GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllStd;
YShuffAllAve = zeros(height(DataAll1(1).sbd.AmpErrTargSpdT_40_2),length(XAve));
YShuffAllStd = zeros(height(DataAll1(1).sbd.AmpErrTargSpdT_40_2),length(XAve));

for iCond = CondIComp(1,1:end)
    nexttile
    % insert the data
    YBootsAll = zeros(SubjSize,length(XAve));
    YShuffAll = zeros(SubjSize,length(XAve));
    hold on

    %%%%% plot the individual direction error %%%%%
    for iSubj = 1:SubjSize
        AmpErrTargSpdT_40_2 = DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2;
        YBootsAll(iSubj,:) = AmpErrTargSpdT_40_2.YBoots{iCond}.SampYAveAve;
        % plot(XAve,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    end
    plot(repmat(XAve,height(YBootsAll),1)',YBootsAll','color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)

    %%%%% plot the average dir error %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(XAve,YBootsAllAve(iCond,:),YBootsAllStd(iCond,:));
    set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

    %%%%% get the individual direction shuffle
    for iSubj = 1:SubjSize
        AmpErrTargSpdT_40_2 = DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2;
        YShuffAll(iSubj,:) = AmpErrTargSpdT_40_2.YShuffS{iCond}.ShuffYAveAve;
        % plot(XAve,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    end
    YShuffAllAve(iCond,:) = mean(YShuffAll,'omitmissing');
    YShuffAllStd(iCond,:) = std(YShuffAll,'omitmissing');

    %%%%% plot the average shuffle dir error %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(XAve,YShuffAllAve(iCond,:),YShuffAllStd(iCond,:));
    set(hl1,'color','k','LineStyle','--','LineWidth',2.5);
    set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.4,'EdgeColor','none')

    %%%%% add the permutation test
    % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
    [clusters, p_values, ~, ~ ] = permutest(YBootsAll', YShuffAll','true', 0.05, 1000, 'true');
    F_CartPlotSigBar_Cluster(clusters, XAve, p_values, 0.05, 1.6);
    hold off

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([-5,2])

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    if iCond == 1
        xlabel('Targ Dir at Sacc End, deg')
        ylabel('Amp Error, deg')
    end

    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)

    % GroupData.AmpErrTargSpdTAvg_40_2.YBootsAll{iCond} = YBootsAll;
    % GroupData.AmpErrTargSpdTAvg_40_2.YShuffAll{iCond} = YShuffAll;
    GroupData.AmpErrTargSpdTAvg_40_2.clusters1{iCond} = clusters;
    GroupData.AmpErrTargSpdTAvg_40_2.p_values1{iCond} = p_values;
end

savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_AllCondi_40_2_Stat','.fig']);
savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_AllCondi_40_2_Stat','.png']);

% GroupData.AmpErrTargSpdTAvg_40_2.YShuffAllAve = YShuffAllAve;
% GroupData.AmpErrTargSpdTAvg_40_2.YShuffAllStd = YShuffAllStd;

%% 11. the bootstrap and shuffling of circ_xcorr on amplitude error data, stationary and moving conditions
ReTime = 1000;
for iSubj = 1:SubjSize
    sbd = DataAll1(iSubj).sbd;
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);
    iSubFig = 0;

    % take the stationary condition
    XVsta = sbd.AmpErrTargSpdT_40_2.XV{1};
    YVsta = sbd.AmpErrTargSpdT_40_2.YV{1};
    XAvesta = sbd.AmpErrTargSpdT_40_2.XAve{1};
    YAvesta = sbd.AmpErrTargSpdT_40_2.YAve{1};
    YBootssta = sbd.AmpErrTargSpdT_40_2.YBoots{1}.SampYAveAve;
    YBootsstaAll = sbd.AmpErrTargSpdT_40_2.YBoots{1}.SampYAve;
    YShuffstaAll = sbd.AmpErrTargSpdT_40_2.YShuffS{1}.ShuffYAve;

    for iCond = 2:4
        iSubFig = iSubFig+1;
        % take the moving condition data
        XV = sbd.AmpErrTargSpdT_40_2.XV{iCond};
        YV = sbd.AmpErrTargSpdT_40_2.YV{iCond};
        XAve = sbd.AmpErrTargSpdT_40_2.XAve{iCond};
        YAve = sbd.AmpErrTargSpdT_40_2.YAve{iCond};
        YBoots = sbd.AmpErrTargSpdT_40_2.YBoots{iCond}.SampYAveAve;
        YBootsAll = sbd.AmpErrTargSpdT_40_2.YBoots{iCond}.SampYAve;
        YShuffAll = sbd.AmpErrTargSpdT_40_2.YShuffS{iCond}.ShuffYAve;

        %%%%% stationary and moving conditions %%%%%
        subplot(2,3,iSubFig)
        hold on
        xline(deg2rad([0,90,180,270,360]),'k--','LineWidth', 1)
        yline(0,'k--','LineWidth', 1)
        % plot the stationary condition
        scatter(XVsta, YVsta, 'MarkerFaceColor',colorRGB(1,:),'MarkerEdgeColor','none');
        % plot the moving condition
        scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

        % plot the stationary and moving bootstrap
        plot(XAvesta,YBootssta,'k--','LineWidth',2);
        plot(XAve,YBoots,'k-','LineWidth',2);
        hold off

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim(ylimAmpErrOri)

        title(LegText{iCond},'FontWeight','normal');
        if iCond == 2 || iCond == 5
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Amp Error, °')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        subplot(2,3,iSubFig+3);
        hold on
        XzBoots = F_BootSCircXCorr(XAve, YBootsAll, YBootsstaAll, YBootsAll, YShuffstaAll, ReTime);

        [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI90Diff]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

        [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI90Diff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

        lagsX = sbd.AmpErrTargSpdT_40_2.lagsX_Avg{iCond};
        % lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
        % lagsX = [-fliplr(lagsX),0,lagsX];
        % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
        % [r, ~, ~] = circxcorr(YBoots, YBootssta, length(XAve)-1, 'loop');
        % % [r,~] = cxcorr(YBootsDeMean,YBootsstaDeMean);
        % scatter(lagsX,r,50,colorRGB2(iCond,:),'MarkerFaceColor','none','LineWidth',0.3)

        uistack(hl1, 'top')

        % mark the significancy
        pmask = XzBoots.zDiffLCI90 >=0 | XzBoots.zDiffUCI90 <=0; % sig ==1, non sig ==0
        pmask = ~pmask;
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
        xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
        if iCond == 2 || iCond == 5
            xlabel('Phase Shift')
            % ylabel('r, normalized xcorr')
            ylabel('z, cxcorr')
        end
        set(gca,'Fontsize',16)
        %
        % save the data into sbd.AmpErrTargSpdT_40_2

        % sbd.AmpErrTargSpdT_40_2.XrBoots{iCond} = XzBoots;
        % sbd.AmpErrTargSpdT_40_2.pmask{iCond} = pmask;
        % sbd.AmpErrTargSpdT_40_2.lagsX_Avg{iCond} = lagsX;
        % sbd.AmpErrTargSpdT_40_2.r_Avg{iCond} = r;
        sbd.AmpErrTargSpdT_40_2.XzBoots_M2S{iCond} = XzBoots;
        sbd.AmpErrTargSpdT_40_2.zpmask_M2S_90{iCond} = pmask; % CI at 90 % instead of 95
        sbd.AmpErrTargSpdT_40_2.zlagsX_Avg_M2S_90{iCond} = lagsX;
        % sbd.AmpErrTargSpdT_40_2.zpmask_M2S{iCond} = pmask;
        % sbd.AmpErrTargSpdT_40_2.zlagsX_Avg_M2S{iCond} = lagsX;
        % sbd.AmpErrTargSpdT_40_2.zmaxs_M2S{iCond} = zmaxs;
        % sbd.AmpErrTargSpdT_40_2.zLocs_M2S{iCond} = Locs;
        % sbd.AmpErrTargSpdT_40_2.zlagsXmaxs_M2S{iCond} = lagsXmaxs;
        % sbd.AmpErrTargSpdT_40_2.zmax_M2S(iCond) = zmax;
        % sbd.AmpErrTargSpdT_40_2.zlagsXmax_M2S(iCond) = zlagsXmax;
        % sbd.AmpErrTargSpdT_40_2.zLocMax_M2S(iCond) = zLocMax;
        % sbd.AmpErrTargSpdT_40_2.zpmax_M2S(iCond) = zpmax;

    end
    sgtitle(PartInfo.Names{iSubj})

    DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2 = sbd.AmpErrTargSpdT_40_2;
    % save this figure: phase shift from
    % savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_Circxcorr_r2z_Stat_90CI_M2S_',PartInfo.Names{iSubj},'.fig']);
    % savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_Circxcorr_r2z_Stat_90CI_M2S_',PartInfo.Names{iSubj},'.png'])
end

%% 10. the bootstrap and shuffling of circ_xcorr on amplitude error data, between moving conditions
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
        XV1 = sbd.AmpErrTargSpdT_40_2.XV{iCond1};
        YV1 = sbd.AmpErrTargSpdT_40_2.YV{iCond1};
        XAve1 = sbd.AmpErrTargSpdT_40_2.XAve{iCond1};
        YAve1 = sbd.AmpErrTargSpdT_40_2.YAve{iCond1};
        YBoots1 = sbd.AmpErrTargSpdT_40_2.YBoots{iCond1}.SampYAveAve;
        YBootsAll1 = sbd.AmpErrTargSpdT_40_2.YBoots{iCond1}.SampYAve;
        YShuffAll1 = sbd.AmpErrTargSpdT_40_2.YShuffS{iCond1}.ShuffYAve;
        % take the moving condition data 2
        XV2 = sbd.AmpErrTargSpdT_40_2.XV{iCond2};
        YV2 = sbd.AmpErrTargSpdT_40_2.YV{iCond2};
        XAve2 = sbd.AmpErrTargSpdT_40_2.XAve{iCond2};
        YAve2 = sbd.AmpErrTargSpdT_40_2.YAve{iCond2};
        YBoots2 = sbd.AmpErrTargSpdT_40_2.YBoots{iCond2}.SampYAveAve;
        YBootsAll2 = sbd.AmpErrTargSpdT_40_2.YBoots{iCond2}.SampYAve;
        YShuffAll2 = sbd.AmpErrTargSpdT_40_2.YShuffS{iCond2}.ShuffYAve;

        %%%%% stationary and moving conditions %%%%%
        subplot(2,3,iComp)
        hold on
        xline(deg2rad([0,90,180,270,360]),'k--','LineWidth', 1)
        yline(0,'k--','LineWidth', 1)
        % plot the moving condition 2
        scatter(XV2, YV2, 'MarkerFaceColor',colorRGB1(iCond2,:),'MarkerEdgeColor','none','MarkerFaceAlpha',0.6);
        % plot the moving condition 1
        scatter(XV1, YV1, 'MarkerFaceColor',colorRGB1(iCond1,:),'MarkerEdgeColor','none','MarkerFaceAlpha',0.6);

        % plot the stationary and moving bootstrap
        plot(XAve2,YBoots2,'Color',colorRGB2(iCond2,:),'LineWidth',2);
        plot(XAve1,YBoots1,'Color',colorRGB2(iCond1,:),'LineWidth',2);
        hold off

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim([-5,5])

        title(CompGrpTt{iComp},'FontWeight','normal');
        if iComp == 1
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Amp Error, °')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        subplot(2,3,iComp+3);
        hold on
        XzBoots = F_BootSCircXCorr(XAve1, YBootsAll1, YBootsAll2,YBootsAll1, YShuffAll2, ReTime);

        [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI90Diff]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB(iCond1,:),'FaceAlpha',0.6,'EdgeColor','none')

        [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI90Diff]');
        set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

        % % have to remove the nan ones
        % XAve1(isnan(YBoots1)) = [];
        % YBootssta(isnan(YBoots1)) = [];
        % YBoots1(isnan(YBoots1)) = [];
        %
        % lagsX = cumsum(XAve1(2:end) - XAve1(1:end-1));
        % lagsX = [-fliplr(lagsX),0,lagsX];
        % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
        % [r, ~, ~] = circxcorr(YBoots1, YBoots2, length(XAve1)-1, 'loop');
        % % [r,~] = cxcorr(YBootsDeMean,YBootsstaDeMean);
        % scatter(lagsX,r,50,colorRGB2(iCond1,:),'MarkerFaceColor','none','LineWidth',0.3)
        lagsX = sbd.AmpErrTargSpdT_40_2.lagsX_Avg_M2M{iComp};

        uistack(hl1, 'top')

        % mark the significancy
        pmask = XzBoots.zDiffLCI90 >=0 | XzBoots.zDiffUCI90 <=0; % sig ==1, non sig ==0
        pmask = ~pmask;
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
            xlabel('Phase Shift')
            % ylabel('r, normalized xcorr')
            ylabel('r, cxcorr')
        end
        set(gca,'Fontsize',16)
        %
        % save the data into sbd.AmpErrTargSpdT_40_2
        %
        % sbd.AmpErrTargSpdT_40_2.CompGrp{iComp} = CompGrp;
        % sbd.AmpErrTargSpdT_40_2.XrBoots_M2M{iComp} = XzBoots;
        % sbd.AmpErrTargSpdT_40_2.pmask_M2M{iComp} = pmask;
        % sbd.AmpErrTargSpdT_40_2.lagsX_Avg_M2M{iComp} = lagsX;
        % sbd.AmpErrTargSpdT_40_2.r_Avg_M2M{iComp} = r;
        sbd.AmpErrTargSpdT_40_2.XzBoots_M2M{iComp} = XzBoots;
        sbd.AmpErrTargSpdT_40_2.zpmask_M2M_90{iComp} = pmask;
        % sbd.AmpErrTargSpdT_40_2.zpmask_M2M{iComp} = pmask;
        % sbd.AmpErrTargSpdT_40_2.zlagsX_Avg_M2M{iComp} = lagsX;
        % sbd.AmpErrTargSpdT_40_2.zmaxs_M2M{iComp} = zmaxs;
        % sbd.AmpErrTargSpdT_40_2.zLocs_M2M{iComp} = Locs;
        % sbd.AmpErrTargSpdT_40_2.zlagsXmaxs_M2M{iComp} = lagsXmaxs;
        % sbd.AmpErrTargSpdT_40_2.zmax_M2M(iComp) = zmax;
        % sbd.AmpErrTargSpdT_40_2.zlagsXmax_M2M(iComp) = zlagsXmax;
        % sbd.AmpErrTargSpdT_40_2.zLocMax_M2M(iComp) = zLocMax;
        % sbd.AmpErrTargSpdT_40_2.zpmax_M2M(iComp) = zpmax;

    end
    sgtitle(PartInfo.Names{iSubj})
    %
    DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2 = sbd.AmpErrTargSpdT_40_2;
    % % save this figure: phase shift from
    savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_Circxcorr_r2z_Stat_90CI_M2M_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_Circxcorr_r2z_Stat_90CI_M2M_',PartInfo.Names{iSubj},'.png'])
end

%% 10. the ppl level of R value observation and chance on amplitude error, stationary to moving
iCond = 0;
ReTime = 1000;

% % take all the bootstrap pool and shuffle pool from each subj
% YBootsPoolAll = cell(4,1);
% YShuffPoolAll = cell(4,1);
% for iSubj = 1:SubjSize
%     DirErrTargSpdT_40_2 = DataAll1(iSubj).sbd.DirErrTargSpdT_40_2;
%     for iCond = CondIComp(1,:)
%         YBootsPoolAll{iCond}{iSubj} = DirErrTargSpdT_40_2.YBoots{iCond}.SampYAve;
%         YShuffPoolAll{iCond}{iSubj} = DirErrTargSpdT_40_2.YShuffS{iCond}.ShuffYAve;
%     end
% end
% GroupData.DirErrTargSpdTAvg_40_2.YBootsPoolAll = YBootsPoolAll;
% GroupData.DirErrTargSpdTAvg_40_2.YShuffPoolAll = YShuffPoolAll;

XAve = GroupData.AmpErrTargSpdTAvg_40_2.XAve;
YBootsPoolAll = GroupData.AmpErrTargSpdTAvg_40_2.YBootsPoolAll;
YShuffPoolAll = GroupData.AmpErrTargSpdTAvg_40_2.YShuffPoolAll;
YBootsAllAve = GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllAve;
YBootsAllStd = GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllStd;
YShuffAllAve = GroupData.AmpErrTargSpdTAvg_40_2.YShuffAllAve;
YShuffAllStd = GroupData.AmpErrTargSpdTAvg_40_2.YShuffAllStd;

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);
iSubFig = 0;

YBootsAllAveSta = YBootsAllAve(1,:);
YBootsAllStdSta = YBootsAllStd(1,:);
YShuffAllAveSta = YShuffAllAve(1,:);
YShuffAllStdSta = YShuffAllStd(1,:);

for iCond = CondIComp(1,2:end)
    iSubFig = iSubFig+1;

    %%%%% plot the average dir error %%%%%
    subplot(2,3,iSubFig)
    hold on
    % use boundedline to plot which can also skip the nan point
    % plot stationary condition
    [hl1,hp] = boundedline(XAve,YBootsAllAveSta,YBootsAllStdSta);
    set(hl1,'color',colorRGB2(1,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB2(1,:),'FaceAlpha',0.3,'EdgeColor','none')

    [hl2,hp] = boundedline(XAve,YBootsAllAve(iCond,:),YBootsAllStd(iCond,:));
    set(hl2,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([-5,5])

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    legend([hl1,hl2],{SpdName{1},SpdName{iCond}},'Box','Off','AutoUpdate','off','FontSize',15)

    title(SpdName{iCond},'FontWeight','normal');
    if iCond == 2 || iCond == 5
        xlabel('Targ Direction at Sacc End, °')
        ylabel('Sacc Amp Error, °')
    end
    set(gca,'Fontsize',16)

    %%%%% xcorr normalized one %%%%%
    % have to remove the nan ones
    subplot(2,3,iSubFig+3);
    hold on
    XzBoots = F_BootSCircXCorrPPL(XAve,YBootsPoolAll{iCond}, YBootsPoolAll{1},...
        YBootsPoolAll{iCond}, YShuffPoolAll{1}, ReTime);
    % XzBoots = GroupData.AmpErrTargSpdTAvg_40_2.XrBootsM2S{iCond};

    [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI90Diff]');
    set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
    set(hp,'FaceColor',colorRGB(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

    [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI90Diff]');
    set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
    set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

    % lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
    % lagsX = [-fliplr(lagsX),0,lagsX];
    %
    % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
    % [r, p, ~] = circxcorr(YBootsAllAve(iCond,:), YBootsAllAveSta, length(XAve)-1, 'loop');
    lagsX = GroupData.AmpErrTargSpdTAvg_40_2.lagsXM2S{iCond};
    % r = GroupData.AmpErrTargSpdTAvg_40_2.r_AvgM2S{iCond};

    % scatter(lagsX,r,50,colorRGB2(iCond,:),'MarkerFaceColor','none','LineWidth',0.3)

    uistack(hl1, 'top')

    % % mark the significancy
    % pmask = XrBoots.rDiffLCI95 >=0 | XrBoots.rDiffUCI95 <=0; % sig ==1, non sig ==0
    % pmask = ~pmask;
    pmask = XzBoots.zDiffLCI90 >=0 | XzBoots.zDiffUCI90 <=0; % sig ==1, non sig ==0
    pmask = ~pmask;
    % pmask = GroupData.AmpErrTargSpdTAvg_40_2.pmaskM2S{iCond};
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
    if iCond == 2
        xlabel('Phase Shift')
        ylabel('z, cxcorr')
    end
    set(gca,'Fontsize',16)
    hold off

    % GroupData.AmpErrTargSpdTAvg_40_2.XrBootsM2S{iCond} = XrBoots;
    % GroupData.AmpErrTargSpdTAvg_40_2.pmaskM2S{iCond} = pmask;
    % GroupData.AmpErrTargSpdTAvg_40_2.lagsXM2S{iCond} = lagsX;
    % GroupData.AmpErrTargSpdTAvg_40_2.r_AvgM2S{iCond} = r;
    GroupData.AmpErrTargSpdTAvg_40_2.XzBoots_M2S{iCond} = XzBoots;
    GroupData.AmpErrTargSpdTAvg_40_2.zpmask_M2S_90{iCond} = pmask;
    % GroupData.AmpErrTargSpdTAvg_40_2.zpmask_M2S{iCond} = pmask;
    % GroupData.AmpErrTargSpdTAvg_40_2.zmaxs_M2S{iCond} = zmaxs;
    % GroupData.AmpErrTargSpdTAvg_40_2.zLocs_M2S{iCond} = Locs;
    % GroupData.AmpErrTargSpdTAvg_40_2.zlagsXmaxs_M2S{iCond} = lagsXmaxs;
    % GroupData.AmpErrTargSpdTAvg_40_2.zmax_M2S(iCond) = zmax;
    % GroupData.AmpErrTargSpdTAvg_40_2.zlagsXmax_M2S(iCond) = zlagsXmax;
    % GroupData.AmpErrTargSpdTAvg_40_2.zLocMax_M2S(iCond) = zLocMax;
    % GroupData.AmpErrTargSpdTAvg_40_2.zpmax_M2S(iCond) = zpmax;

end
% savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_Circxcorr_All_r2z_Stat_90CI_1','.fig']);
% savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_Circxcorr_All_r2z_Stat_90CI_1','.png']);


%% 11. the ppl level of R value observation and chance on amplitude error, moving to moving
ReTime = 1000;
CompGrp = [3,2;4,2;4,3]; %30 with 15, 45 with 15, 45 with 30

XAve = GroupData.AmpErrTargSpdTAvg_40_2.XAve;
YBootsPoolAll = GroupData.AmpErrTargSpdTAvg_40_2.YBootsPoolAll;
YShuffPoolAll = GroupData.AmpErrTargSpdTAvg_40_2.YShuffPoolAll;
YBootsAllAve = GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllAve;
YBootsAllStd = GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllStd;
YShuffAllAve = GroupData.AmpErrTargSpdTAvg_40_2.YShuffAllAve;
YShuffAllStd = GroupData.AmpErrTargSpdTAvg_40_2.YShuffAllStd;

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);

for iComp = 1:3 % length of compgrp
    iCond1 = CompGrp(iComp,1); iCond2 = CompGrp(iComp,2);

    % take moving grp 1
    YBootsPoolAll1 = YBootsPoolAll{iCond1};
    YShuffPoolAll1 = YShuffPoolAll{iCond1};
    YBootsAllAve1 = YBootsAllAve(iCond1,:);
    YBootsAllStd1 = YBootsAllStd(iCond1,:);
    YShuffAllAve1 = YShuffAllAve(iCond1,:);
    YShuffAllStd1 = YShuffAllStd(iCond1,:);

    % take moving grp 2
    YBootsPoolAll2 = YBootsPoolAll{iCond2};
    YShuffPoolAll2 = YShuffPoolAll{iCond2};
    YBootsAllAve2 = YBootsAllAve(iCond2,:);
    YBootsAllStd2 = YBootsAllStd(iCond2,:);
    YShuffAllAve2 = YShuffAllAve(iCond2,:);
    YShuffAllStd2 = YShuffAllStd(iCond2,:);

    %%%%% plot the average dir error %%%%%
    subplot(2,3,iComp)
    hold on
    % use boundedline to plot which can also skip the nan point
    % plot stationary condition
    [hl1,hp] = boundedline(XAve,YBootsAllAve1,YBootsAllStd1);
    set(hl1,'Color',colorRGB2(iCond1,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB1(iCond1,:),'FaceAlpha',0.5,'EdgeColor','none')

    [hl2,hp] = boundedline(XAve,YBootsAllAve2,YBootsAllStd2);
    set(hl2,'color',colorRGB2(iCond2,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB1(iCond2,:),'FaceAlpha',0.5,'EdgeColor','none')
    uistack(hl1, 'top')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([-5,5])

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    legend([hl1,hl2],{SpdName{iCond1},SpdName{iCond2}},'Box','Off','AutoUpdate','off','FontSize',15)

    title(CompGrpTt{iComp},'FontWeight','normal');
    if iComp == 1
        xlabel('Targ Direction at Sacc End, °')
        ylabel('Sacc Amp Error, °')
    end
    set(gca,'Fontsize',16)

    %%%%% xcorr normalized one %%%%%
    % have to remove the nan ones
    subplot(2,3,iComp+3);
    hold on
    XzBoots = F_BootSCircXCorrPPL(XAve,YBootsPoolAll1, YBootsPoolAll2, YBootsPoolAll1, YShuffPoolAll2, ReTime);

    % XzBoots = GroupData.AmpErrTargSpdTAvg_40_2.XrBootsM2M{iComp};

    [hl1,hp] = boundedline(XzBoots.lagsX,XzBoots.zBootsAvg,[XzBoots.zBootsLCI90Diff;XzBoots.zBootsUCI90Diff]');
    set(hl1,'color','k','LineStyle','-','LineWidth',1);
    set(hp,'FaceColor',colorRGB(iCond1,:),'FaceAlpha',0.6,'EdgeColor','none')

    [hl2,hp] = boundedline(XzBoots.lagsX,XzBoots.zShuffAvg,[XzBoots.zShuffLCI90Diff;XzBoots.zShuffUCI90Diff]');
    set(hl2,'color','k','LineStyle','--','LineWidth',1);
    set(hp,'FaceColor',[0.3 0.3 0.3],'FaceAlpha',0.2,'EdgeColor','none')

    % lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
    % lagsX = [-fliplr(lagsX),0,lagsX];
    % % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
    % [r, ~, ~] = circxcorr(YBootsAllAve1, YBootsAllAve2, length(XAve)-1, 'loop');
    % % scatter(lagsX,r,50,colorRGB2(iCond1,:),'MarkerFaceColor','none','LineWidth',0.3)
    lagsX = GroupData.AmpErrTargSpdTAvg_40_2.lagsXM2M{iComp};
    % r = GroupData.DirErrTargSpdTAzvg_40_2.r_AvgM2M{iComp};

    uistack(hl1, 'top')

    % % mark the significancy
    % pmask = XrBoots.rDiffLCI95 >=0 | XrBoots.rDiffUCI95 <=0; % sig ==1, non sig ==0
    % pmask = ~pmask;
    pmask = XzBoots.zDiffLCI90 >=0 | XzBoots.zDiffUCI90 <=0; % sig ==1, non sig ==0
    pmask = ~pmask;
    % pmask = GroupData.AmpErrTargSpdTAvg_40_2.pmaskM2M{iComp};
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
    if iComp == 1
        xlabel('Phase Shift')
        ylabel('z, cxcorr')
    end
    set(gca,'Fontsize',16)
    hold off

    % GroupData.AmpErrTargSpdTAvg_40_2.CompGrp{iComp} = CompGrp;
    % GroupData.AmpErrTargSpdTAvg_40_2.XrBootsM2M{iComp} = XrBoots;
    % GroupData.AmpErrTargSpdTAvg_40_2.pmaskM2M{iComp} = pmask;
    % GroupData.AmpErrTargSpdTAvg_40_2.lagsXM2M{iComp} = lagsX;
    % GroupData.AmpErrTargSpdTAvg_40_2.r_AvgM2M{iComp} = r;
    GroupData.AmpErrTargSpdTAvg_40_2.XzBoots_M2M{iComp} = XzBoots;
    GroupData.AmpErrTargSpdTAvg_40_2.zpmask_M2M_90{iComp} = pmask;
    % GroupData.AmpErrTargSpdTAvg_40_2.zpmask_M2M{iComp} = pmask;
    % GroupData.AmpErrTargSpdTAvg_40_2.zmaxs_M2M{iComp} = zmaxs;
    % GroupData.AmpErrTargSpdTAvg_40_2.zLocs_M2M{iComp} = Locs;
    % GroupData.AmpErrTargSpdTAvg_40_2.zlagsXmaxs_M2M{iComp} = lagsXmaxs;
    % GroupData.AmpErrTargSpdTAvg_40_2.zmax_M2M(iComp) = zmax;
    % GroupData.AmpErrTargSpdTAvg_40_2.zlagsXmax_M2M(iComp) = zlagsXmax;
    % GroupData.AmpErrTargSpdTAvg_40_2.zLocMax_M2M(iComp) = zLocMax;
    % GroupData.AmpErrTargSpdTAvg_40_2.zpmax_M2M(iComp) = zpmax;

end
% savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_Circxcorr_All_r2z_Stat_90CI_M2M_1','.fig']);
% savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_Circxcorr_All_r2z_Stat_90CI_M2M_1','.png']);

%% 13 summary the significant locations (pmask location) for amp error
iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,62,992,810]);

AmpErrTargSpdTAvg_40_2 = GroupData.AmpErrTargSpdTAvg_40_2;
Circ_Corr_CompGrp = AmpErrTargSpdTAvg_40_2.Circ_Corr_CompGrp;
% define color
% colorData = colorRGB(Circ_Corr_CompGrp(:,1),:); % normal
% colorData1 = colorRGB1(Circ_Corr_CompGrp(:,1),:); % light
colorData2 = colorRGB2(Circ_Corr_CompGrp(:,1),:); % Dark
CompGrpTitle = {'15 to Sta','30 to Sta','45 to Sta','30 to 15','45 to 15','45 to 30'};

% Define subplots order
suborder = [1 2 3 5 6 7 4 8];

lagsX = rad2deg(AmpErrTargSpdTAvg_40_2.lagsXM2M{1});
zpmask_M2SAvg = AmpErrTargSpdTAvg_40_2.zpmask_M2S(2:end);
zpmask_M2MAvg = AmpErrTargSpdTAvg_40_2.zpmask_M2M(1:end);
zpmaskAvg = [zpmask_M2SAvg, zpmask_M2MAvg];
zpmaskAvg_zPst = cell(size(zpmaskAvg));

z_M2SAvg = cell(1,3); z_M2MAvg = cell(1,3);
for iCond = 2:4
    % take the stationary condition z value first
    z_M2SAvg{iCond-1} = AmpErrTargSpdTAvg_40_2.XzBoots_M2S{iCond}.zBootsAvg;
    % then take the moving conditions
    z_M2MAvg{iCond-1} = AmpErrTargSpdTAvg_40_2.XzBoots_M2M{iCond-1}.zBootsAvg;
end
z_Avg = [z_M2SAvg,z_M2MAvg];

% save all single subject data...
zpmask_All = cell(1,length(Circ_Corr_CompGrp));
zAll_All = cell(1,length(Circ_Corr_CompGrp));
zShuffAll_All = cell(1,length(Circ_Corr_CompGrp));
zpmask_zPst_All = cell(1,length(Circ_Corr_CompGrp));

for iSubj = 1:SubjSize
    AmpErrTargSpdT_40_2 = DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2;
    zpmask_M2S = AmpErrTargSpdT_40_2.zpmask_M2S(2:end);
    zpmask_M2M = AmpErrTargSpdT_40_2.zpmask_M2M(1:end-1);
    zpmask = [zpmask_M2S;zpmask_M2M];

    z_M2S = cell(1,3); z_M2M = cell(1,3);
    % also need to save the shuffle results
    zShuff_M2S = cell(1,3); zShuff_M2M = cell(1,3);
    for iCond = 1:3
        % take the stationary condition z value first
        z_M2S{iCond} = AmpErrTargSpdT_40_2.XzBoots_M2S{iCond+1}.zBootsAvg;
        zShuff_M2S{iCond} = AmpErrTargSpdT_40_2.XzBoots_M2S{iCond+1}.zShuffAvg;
        % then take the moving conditions
        z_M2M{iCond} = AmpErrTargSpdT_40_2.XzBoots_M2M{iCond}.zBootsAvg;
        zShuff_M2M{iCond} = AmpErrTargSpdT_40_2.XzBoots_M2M{iCond}.zShuffAvg;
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
    % DirErrTargSpdT_40_2.zpmask = zpmask;
    % DirErrTargSpdT_40_2.zAll = zAll;
    % DirErrTargSpdT_40_2.zpmask_zPst = zpmask_zPst;
    % DataAll1(iSubj).sbd.DirErrTargSpdT_40_2 = DirErrTargSpdT_40_2;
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
% 
% % save the variables
AmpErrTargSpdTAvg_40_2.zpmask_All = zpmask_All;
AmpErrTargSpdTAvg_40_2.zAll_All = zAll_All;
AmpErrTargSpdTAvg_40_2.zShuffAll_All = zShuffAll_All;
AmpErrTargSpdTAvg_40_2.zpmask_zPst_All = zpmask_zPst_All;
AmpErrTargSpdTAvg_40_2.zpmaskAvg = zpmaskAvg;
AmpErrTargSpdTAvg_40_2.z_Avg = z_Avg;
AmpErrTargSpdTAvg_40_2.zpmask_zPst = zpmaskAvg_zPst;
AmpErrTargSpdTAvg_40_2.pLocX = pLocX;
AmpErrTargSpdTAvg_40_2.pLocX_avg = pLocX_avg;
GroupData.AmpErrTargSpdTAvg_40_2 = AmpErrTargSpdTAvg_40_2;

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

savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_Circxcorr_r2z_Stat_All_PhaseComp_SigLoc_Summary_1','.fig']);
savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_Circxcorr_r2z_Stat_All_PhaseComp_SigLoc_Summary_1','.png']);

%% 6. all kde check the permutation significancy
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

StepSZ = deg2rad(2); % the size of step
fSigma = 0.3;

t = tiledlayout('flow');

vfPDFSamples = DataAll1(1).sbd.vfPDFSamples(1:end-1);
[vfPDFSamplesWarp,I] = sort(mod(vfPDFSamples-pi/2,pi*2));
KDESpdAllAve = zeros(length(CondIComp),length(vfPDFSamples));
KDESpdAllStd = zeros(length(CondIComp),length(vfPDFSamples));
KDESpdAllAveWarp = zeros(length(CondIComp),length(vfPDFSamples));
KDESpdAllStdWarp = zeros(length(CondIComp),length(vfPDFSamples));
% get the uniform estimation
UniEst = circ_ksdensity(0:deg2rad(1):(2*pi-deg2rad(1)), vfPDFSamples, [0, 2*pi], fSigma);
UniEstAll = repmat(UniEst,SubjSize,1);

for iCond = CondIComp(1,1:end)
    nexttile
    % insert the data
    KDESpdAll = zeros(SubjSize,length(vfPDFSamples));
    KDESpdAllWrap = zeros(SubjSize,length(vfPDFSamples));

    hold on
    %%%%% plot the individual KDE error
    for iSubj = 1:SubjSize
        KDESpdAll(iSubj,:) = DataAll1(iSubj).sbd.vfEstimateEyeEndComb(iCond,1:end-1);
        KDESpdAllWrap(iSubj,:) = KDESpdAll(iSubj,I);
        % plot(XAve,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    end
    plot(repmat(vfPDFSamplesWarp,SubjSize,1)',KDESpdAllWrap','color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    % plot(repmat(vfPDFSamples,SubjSize,1)',KDESpdAll','color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)

    %%%%% plot the average KDE error %%%%%
    KDESpdAllAve(iCond,:) = mean(KDESpdAll, 'omitmissing');
    KDESpdAllStd(iCond,:) = std(KDESpdAll, 'omitmissing');
    KDESpdAllAveWarp(iCond,:) = mean(KDESpdAllWrap, 'omitmissing');
    KDESpdAllStdWarp(iCond,:) = std(KDESpdAllWrap, 'omitmissing');
    % Plot the average KDE error
    [hl1,hp] = boundedline(vfPDFSamplesWarp,KDESpdAllAveWarp(iCond,:),KDESpdAllStdWarp(iCond,:));
    % [hl1,hp] = boundedline(vfPDFSamples,KDESpdAllAve(iCond,:),KDESpdAllStd(iCond,:));
    set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.6,'EdgeColor','none')

    %%%%% plot the uniform KDE error
    plot(vfPDFSamplesWarp,UniEst,'k--','LineWidth', 2.5)

    %%%%% add the permutation test
    [clusters, p_values, ~, ~ ] = permutest(KDESpdAllWrap', UniEstAll','true', 0.05, 1000, 'true');
    F_CartPlotSigBar_Cluster(clusters, vfPDFSamplesWarp, p_values, 0.05, 0.35);
    hold off

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    % xticklabels([0,90,180,270,0])
    xlim(deg2rad([-5,365]))

    ylim([0,0.45])

    title(SpdName{iCond});
    if iCond == 1
        xlabel('Sacc Dir °')
        ylabel('KDE')
    end
    set(gca,'Fontsize',16)

    %%%%% Save the data
    % GroupData.KDEEyeEndSpd.KDESpdAll{iCond} = KDESpdAll;
    % GroupData.KDEEyeEndSpd.KDESpdAllWrap{iCond} = KDESpdAllWrap;
    GroupData.KDEEyeEndSpd.clusters1{iCond} = clusters;
    GroupData.KDEEyeEndSpd.p_values1{iCond} = p_values;

end

% GroupData.KDEEyeEndSpd.vfPDFSamples = vfPDFSamples;
% GroupData.KDEEyeEndSpd.vfPDFSamplesWarp = vfPDFSamplesWarp;
% GroupData.KDEEyeEndSpd.KDESpdAllAve = KDESpdAllAve;
% GroupData.KDEEyeEndSpd.KDESpdAllStd = KDESpdAllStd;
% GroupData.KDEEyeEndSpd.KDESpdAllAveWarp = KDESpdAllAveWarp;
% GroupData.KDEEyeEndSpd.KDESpdAllStdWarp = KDESpdAllStdWarp;
% GroupData.KDEEyeEndSpd.UniEst = UniEst;

% savefig(gcf,[ResultDir,'KDE_Eye_Spd_AllCondi_Stat','.fig']);
% savebigPNG(gcf, [ResultDir,'KDE_Eye_Spd_AllCondi_Stat','.png']);