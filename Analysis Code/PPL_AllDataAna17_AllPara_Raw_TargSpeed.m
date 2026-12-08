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
% Adjusted on Aug 11 2025
%   Plot again on the RT and smooth pursuit
% Adjusted on Sep 24 2025
%   Plot the traces and other stuff for all velocities, for non combined
% Adjusted on Dec 16 2025
% Adjusted on Jan 20 2026
%   plot the Amp Err and Ang Err and Cur and RT as a function of speed

%% Basic info
LegText = [{'Stationary'},{'CCW 15°/s'},{'CCW 30°/s'},{'CCW 45°/s'},{'CW 15'},{'CW 30'},{'CW 45'}];
% CondI = [0,1,3,5]; % CCW
% CondName = 'CCW';
% % CondI = [0,2,4,6];
% % CondName = 'CW';

% CondI = [0,1,3,5,2,4,6]; % CCW % CW
CondI = [1,2,3,4,5,6,7]; % Sta % CCW % CW
CondIComp = [1,2,3,4; 1,5,6,7]; % When I want to compare with stationary
CondICompName = {'CCW','CW'};
CondName = '_AllSubj';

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
    40, 95, 23;... % green),2)
    213, 95, 43;...
    206, 137, 56;... % yellow 238, 169, 60
    40, 95, 23;... % green),2)
    213, 95, 43]/255; %pink/orange

ifDoBasic = 1;
% SubjSize = length(DataAll1);
SubjSize = 13;
iFigAcc = 0;
SecNum = 0;

% -100, -80, -60, -40, -20, 0, Sacc Off
iTime = 1;

LegTextCombine = [{'Stationary'},{'15°/s'},{'30°/s'},{'45°/s'}];
Speeds = {'Stationary', 'S15', 'S30', 'S45'};
SpeedLevels = [0, 15, 30, 45];

%% 0 lost the para stats per spd and vel for each condition so I redo it here
for iSubj = 1:SubjSize
    sbd = DataAll1(iSubj).sbd;
    TarDir = sbd.TarDir;
    TrialStatus = sbd.TrialStatus;
    % for each velocity
    % Curvature
    CurAve = zeros(size(CondI)); CurStd = zeros(size(CondI));
    % Amplitude
    AmpErrAve = zeros(size(CondI)); AmpErrStd = zeros(size(CondI));
    % Direction 
    AngErrAve = zeros(size(CondI)); AngErrStd = zeros(size(CondI));
    % RT
    RTAve = zeros(size(CondI)); RTStd = zeros(size(CondI));
    for iCond = CondI
        datas1 = find(TarDir == iCond & (TrialStatus == 1 | TrialStatus == 5));
        % Curvature
        XV = sbd.SacCurPara_PPD_AmpDir(datas1);
        CurAve(iCond) = circ_mean_nan(XV');
        CurStd(iCond) = circ_std_nan(XV');
        % Amplitude
        XV = sbd.SacAmpErr1(datas1);
        AmpErrAve(iCond) = mean(XV,'omitmissing');
        AmpErrStd(iCond) = std(XV,'omitmissing');
        % Direction
        XV = sbd.SacEndErrAng2ESign(datas1);
        AngErrAve(iCond) = circ_mean_nan(XV');
        AngErrStd(iCond) = circ_std_nan(XV');
        % RT
        XV = sbd.SacRTGoc1(datas1);
        RTAve(iCond) = mean(XV,'omitmissing');
        RTStd(iCond) = std(XV,'omitmissing');
    end
    DataAll1(iSubj).sbd.CurStatsVel = [CurAve; CurStd];
    DataAll1(iSubj).sbd.AmpErrStatsVel = [AmpErrAve; AmpErrStd];
    DataAll1(iSubj).sbd.AngErrStatsVel = [AngErrAve; AngErrStd];
    DataAll1(iSubj).sbd.RTStatsVel = [RTAve; RTStd];

    % for each speed
    % Curvature
    CurAve = zeros(size(CondI)); CurStd = zeros(size(CondI));
    % Amplitude
    AmpErrAve = zeros(size(CondI)); AmpErrStd = zeros(size(CondI));
    % Direction 
    AngErrAve = zeros(size(CondI)); AngErrStd = zeros(size(CondI));
    % RT
    RTAve = zeros(size(CondI)); RTStd = zeros(size(CondI));
    for iCond = CondIComp(1,:)
        datas1 = find(TarDir == CondIComp(1,iCond) & (TrialStatus == 1 | TrialStatus == 5));
        datas2 = find(TarDir == CondIComp(2,iCond) & (TrialStatus == 1 | TrialStatus == 5));
        % Cur
        if iCond == 1
            XV = sbd.SacCurPara_PPD_AmpDir(datas1);
        else
            XV1 = sbd.SacCurPara_PPD_AmpDir(datas1);
            XV2 = sbd.SacCurPara_PPD_AmpDir(datas2);
            XV = [XV1,-XV2];
        end
        CurAve(iCond) = circ_mean_nan(XV');
        CurStd(iCond) = circ_std_nan(XV');
        % Amplitude
        XV = sbd.SacAmpErr1(unique([datas1,datas2]));
        AmpErrAve(iCond) = mean(XV,'omitmissing');
        AmpErrStd(iCond) = std(XV,'omitmissing');
        % Direction
        XV = sbd.SacEndErrAng2ESign(unique([datas1,datas2]));
        AngErrAve(iCond) = circ_mean_nan(XV');
        AngErrStd(iCond) = circ_std_nan(XV');
        % RT
        XV = sbd.SacRTGoc1(unique([datas1,datas2]));
        RTAve(iCond) = mean(XV,'omitmissing');
        RTStd(iCond) = std(XV,'omitmissing');
    end
    DataAll1(iSubj).sbd.CurStatsSpd = [CurAve; CurStd];
    DataAll1(iSubj).sbd.AmpErrStatsSpd = [AmpErrAve; AmpErrStd];
    DataAll1(iSubj).sbd.AngErrStatsSpd = [AngErrAve; AngErrStd];
    DataAll1(iSubj).sbd.RTStatsSpd = [RTAve; RTStd];

end

%% 1 plot the Amp as a function of target velocities
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,1,581,865]);
    SaveName = [];
    SaveName = '/Amp_Vel_AllSubj';
    MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};

    subplot(2,1,1)
    hold on
    X = 1:4;
    AmpAll = [];
    for iSubj = 1:SubjSize
        AmpStatsVel = DataAll1(iSubj).sbd.AmpStatsVel;
        AmpAll(iSubj,:) = AmpStatsVel(1,:);
        errorbar(X, AmpStatsVel(1,CondIComp(1,:)), AmpStatsVel(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
        errorbar(X, AmpStatsVel(1,CondIComp(2,:)), AmpStatsVel(2,CondIComp(2,:)),'LineStyle',':',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    AmpAveAll = mean(AmpAll);
    AmpSEAll = std(AmpAll)/sqrt(SubjSize);
    a = errorbar(X, AmpAveAll(CondIComp(1,:)), AmpSEAll(CondIComp(1,:)),'k-','LineWidth',2);
    b = errorbar(X, AmpAveAll(CondIComp(2,:)), AmpSEAll(CondIComp(2,:)),'k:','LineWidth',2);
    legend([a,b],{'CCW','CW'},"AutoUpdate","off","Box","off",'FontSize',16)
    xticks(X);
    xticklabels(LegTextCombine);
    ylim([4,10])
    xlabel('Target Velocity, deg/s')
    ylabel('Saccade Amplitude, deg')
    set(gca,'FontSize',16)
    hold off

    subplot(2,1,2)
    hold on
    X = 1:4;
    AmpAll = [];
    for iSubj = 1:SubjSize
        AmpStatsSpd = DataAll1(iSubj).sbd.AmpStatsSpd;
        AmpAll(iSubj,:) = AmpStatsSpd(1,:);
        errorbar(X, AmpStatsSpd(1,CondIComp(1,:)), AmpStatsSpd(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    AmpAveAll = mean(AmpAll);
    AmpSEAll = std(AmpAll)/sqrt(SubjSize);
    errorbar(X, AmpAveAll(CondIComp(1,:)), AmpSEAll(CondIComp(1,:)),'k-','LineWidth',2)
    hold off
    xticks(X);
    xticklabels(LegTextCombine);
    ylim([4,10])
    xlabel('Target Speed, deg/s')
    ylabel('Saccade Amplitude, deg')
    set(gca,'FontSize',16)
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end

%% 2 plot the Amp Err as a function of target velocities
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,1,581,865]);
    SaveName = [];
    SaveName = '/AmpErr_Vel_AllSubj';
    MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};

    subplot(2,1,1)
    hold on
    X = 1:4;
    AmpErrAll = [];
    for iSubj = 1:SubjSize
        AmpErrStatsVel = DataAll1(iSubj).sbd.AmpErrStatsVel;
        AmpErrAll(iSubj,:) = AmpErrStatsVel(1,:);
        errorbar(X, AmpErrStatsVel(1,CondIComp(1,:)), AmpErrStatsVel(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
        errorbar(X, AmpErrStatsVel(1,CondIComp(2,:)), AmpErrStatsVel(2,CondIComp(2,:)),'LineStyle',':',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    AmpErrAveAll = mean(AmpErrAll);
    AmpErrSEAll = std(AmpErrAll)/sqrt(SubjSize);
    a = errorbar(X, AmpErrAveAll(CondIComp(1,:)), AmpErrSEAll(CondIComp(1,:)),'k-','LineWidth',2);
    b = errorbar(X, AmpErrAveAll(CondIComp(2,:)), AmpErrSEAll(CondIComp(2,:)),'k:','LineWidth',2);
    legend([a,b],{'CCW','CW'},"AutoUpdate","off","Box","off",'FontSize',16)
    xticks(X);
    xticklabels(LegTextCombine);
    ylim([-4 2])
    xlabel('Target Velocity, deg/s')
    ylabel('Saccade Amplitude Err, deg')
    set(gca,'FontSize',16)
    hold off

    subplot(2,1,2)
    hold on
    X = 1:4;
    AmpErrAll = [];
    for iSubj = 1:SubjSize
        AmpErrStatsSpd = DataAll1(iSubj).sbd.AmpErrStatsSpd;
        AmpErrAll(iSubj,:) = AmpErrStatsSpd(1,:);
        errorbar(X, AmpErrStatsSpd(1,CondIComp(1,:)), AmpErrStatsSpd(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    AmpErrAveAll = mean(AmpErrAll);
    AmpErrSEAll = std(AmpErrAll)/sqrt(SubjSize);
    errorbar(X, AmpErrAveAll(CondIComp(1,:)), AmpErrSEAll(CondIComp(1,:)),'k-','LineWidth',2)
    % Do statistic between AmpErr ave for each subj to 0
    % [h,p,ci,stats] = ttest(AmpErrAll);
    % using repeated anova, make a table for ranova first:
    tData = array2table(AmpErrAll(:,1:4), 'VariableNames', Speeds);
    tSpeed = table(categorical({'Stat','S15','S30','S45'})', 'VariableNames', {'TargetSpeed'});
    rm = fitrm(tData, 'Stationary-S45 ~ 1', 'WithinDesign', tSpeed);
    % Run the ANOVA
    tbl = ranova(rm, 'WithinModel', 'TargetSpeed');
    % disp(tbl);
    % Run this to get the specific linear trend proof!
    linear_weights = [-3; -1; 1; 3];
    [tbl_trend] = ranova(rm, 'WithinModel', linear_weights);
    % disp(tbl_trend);
    GroupData.AmpErrTargSpdAnova.AveAll = AmpErrAveAll;
    GroupData.AmpErrTargSpdAnova.SEAll = AmpErrSEAll;
    GroupData.AmpErrTargSpdAnova.rAnova = tbl;
    GroupData.AmpErrTargSpdAnova.rAnova_lTrend = tbl_trend;

    hold off
    xticks(X);
    xticklabels(LegTextCombine);
    ylim([-4 2])
    xlabel('Target Speed, deg/s')
    ylabel('Saccade Amplitude Err, deg')
    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 3 plot the Ang Err as a function of target velocities
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,1,581,865]);
    SaveName = [];
    SaveName = '/AngErr_Vel_AllSubj';
    MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};

    subplot(2,1,1)
    hold on
    X = 1:4;
    AngErrAll = [];
    for iSubj = 1:SubjSize
        AngErrStatsVel = DataAll1(iSubj).sbd.AngErrStatsVel;
        AngErrAll(iSubj,:) = AngErrStatsVel(1,:);
        errorbar(X, AngErrStatsVel(1,CondIComp(1,:)), AngErrStatsVel(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
        errorbar(X, AngErrStatsVel(1,CondIComp(2,:)), AngErrStatsVel(2,CondIComp(2,:)),'LineStyle',':',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    AngErrAveAll = mean(AngErrAll);
    AngErrSEAll = std(AngErrAll)/sqrt(SubjSize);
    a = errorbar(X, AngErrAveAll(CondIComp(1,:)), AngErrSEAll(CondIComp(1,:)),'k-','LineWidth',2);
    b = errorbar(X, AngErrAveAll(CondIComp(2,:)), AngErrSEAll(CondIComp(2,:)),'k:','LineWidth',2);
    legend([a,b],{'CCW','CW'},"AutoUpdate","off","Box","off",'FontSize',16)
    xticks(X);
    xticklabels(LegTextCombine);
    ylim(deg2rad([-45,45]));
    yticks(deg2rad(-45:15:45));
    yticklabels(-45:15:45);
    xlabel('Target Velocity, deg/s')
    ylabel('Saccade Ang Err, deg')
    set(gca,'FontSize',16)
    hold off

    subplot(2,1,2)
    hold on
    X = 1:4;
    AngErrAll = [];
    for iSubj = 1:SubjSize
        AngErrStatsSpd = DataAll1(iSubj).sbd.AngErrStatsSpd;
        AngErrAll(iSubj,:) = AngErrStatsSpd(1,:);
        errorbar(X, AngErrStatsSpd(1,CondIComp(1,:)), AngErrStatsSpd(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    AngErrAveAll = mean(AngErrAll);
    AngErrSEAll = std(AngErrAll)/sqrt(SubjSize);
    errorbar(X, AngErrAveAll(CondIComp(1,:)), AngErrSEAll(CondIComp(1,:)),'k-','LineWidth',2)
    hold off
    
    % Do statistic between AmpErr ave for each subj to 0
    % [h,p,ci,stats] = ttest(AmpErrAll);
    % using repeated anova, make a table for ranova first:
    tData = array2table(AngErrAll(:,1:4), 'VariableNames', Speeds);
    % tSpeed = table(categorical({'Stat','S15','S30','S45'})', 'VariableNames', {'TargetSpeed'});
    rm = fitrm(tData, 'Stationary-S45 ~ 1', 'WithinDesign', tSpeed);
    % Run the ANOVA
    tbl = ranova(rm, 'WithinModel', 'TargetSpeed');
    disp(tbl);
    % Run this to get the specific linear trend proof!
    % linear_weights = [-3; -1; 1; 3];
    [tbl_trend] = ranova(rm, 'WithinModel', linear_weights);
    disp(tbl_trend);
    GroupData.AngErrTargSpdAnova.AveAll = AngErrAveAll;
    GroupData.AngErrTargSpdAnova.SEAll = AngErrSEAll;
    GroupData.AngErrTargSpdAnova.rAnova = tbl;
    GroupData.AngErrTargSpdAnova.rAnova_lTrend = tbl_trend;

    xticks(X);
    xticklabels(LegTextCombine);
    ylim(deg2rad([-45,45]));
    yticks(deg2rad(-45:15:45));
    yticklabels(-45:15:45);
    xlabel('Target Speed, deg/s')
    ylabel('Saccade Ang Err, deg')
    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4 plot the RT as a function of target velocities
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,1,581,865]);
    SaveName = [];
    SaveName = '/RT_Vel_AllSubj';
    MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};

    subplot(2,1,1)
    hold on
    X = 1:4;
    RTAll = [];
    for iSubj = 1:SubjSize
        RTStats1 = DataAll1(iSubj).sbd.RTStatsVel;
        RTAll(iSubj,:) = RTStats1(1,:);
        errorbar(X, RTStats1(1,CondIComp(1,:)), RTStats1(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
        errorbar(X, RTStats1(1,CondIComp(2,:)), RTStats1(2,CondIComp(2,:)),'LineStyle',':',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    RTAveAll = mean(RTAll);
    RTSEAll = std(RTAll)/sqrt(SubjSize);
    a = errorbar(X, RTAveAll(CondIComp(1,:)), RTSEAll(CondIComp(1,:)),'k-','LineWidth',2);
    b = errorbar(X, RTAveAll(CondIComp(2,:)), RTSEAll(CondIComp(2,:)),'k:','LineWidth',2);
    legend([a,b],{'CCW','CW'},"AutoUpdate","off","Box","off",'FontSize',16)
    xticks(X);
    xticklabels(LegTextCombine);
    ylim([100, 400])
    xlabel('Target Velocity, deg/s')
    ylabel('RT, ms')
    set(gca,'FontSize',16)
    hold off

    % CCW first
    tData = array2table(RTAll(:,CondIComp(1,:)), 'VariableNames', Speeds);
    % tSpeed = table(categorical({'Stat','S15','S30','S45'})', 'VariableNames', {'TargetSpeed'});
    rm = fitrm(tData, 'Stationary-S45 ~ 1', 'WithinDesign', tSpeed);
    % Run the ANOVA
    tbl = ranova(rm, 'WithinModel', 'TargetSpeed');
    disp(tbl);
    % Run this to get the specific linear trend proof!
    % linear_weights = [-3; -1; 1; 3];
    [tbl_trend] = ranova(rm, 'WithinModel', linear_weights);
    disp(tbl_trend);
    GroupData.RTTargSpdAnova.rAnova_CCW = tbl;
    GroupData.RTTargSpdAnova.rAnova_lTrend_CCW = tbl_trend;

    % CW first
    tData = array2table(RTAll(:,CondIComp(2,:)), 'VariableNames', Speeds);
    % tSpeed = table(categorical({'Stat','S15','S30','S45'})', 'VariableNames', {'TargetSpeed'});
    rm = fitrm(tData, 'Stationary-S45 ~ 1', 'WithinDesign', tSpeed);
    % Run the ANOVA
    tbl = ranova(rm, 'WithinModel', 'TargetSpeed');
    disp(tbl);
    % Run this to get the specific linear trend proof!
    % linear_weights = [-3; -1; 1; 3];
    [tbl_trend] = ranova(rm, 'WithinModel', linear_weights);
    disp(tbl_trend);
    GroupData.RTTargSpdAnova.rAnova_CW = tbl;
    GroupData.RTTargSpdAnova.rAnova_lTrend_CW = tbl_trend;

    GroupData.RTTargSpdAnova.AveAll = RTAveAll;
    GroupData.RTTargSpdAnova.SEAll = RTSEAll;

    subplot(2,1,2)
    hold on
    X = 1:4;
    RTAll = [];
    for iSubj = 1:SubjSize
        RTStats2 = DataAll1(iSubj).sbd.RTStatsSpd;
        RTAll(iSubj,:) = RTStats2(1,:);
        errorbar(X, RTStats2(1,CondIComp(1,:)), RTStats2(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    RTAveAll = mean(RTAll);
    RTSEAll = std(RTAll)/sqrt(SubjSize);
    errorbar(X, RTAveAll(CondIComp(1,:)), RTSEAll(CondIComp(1,:)),'k-','LineWidth',2)
    hold off
    xticks(X);
    xticklabels(LegTextCombine);
    ylim([100, 400])
    xlabel('Target Speed, deg/s')
    ylabel('RT, ms')
    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end


%% 5 plot the Cur as a function of target velocities
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,1,581,865]);
    SaveName = [];
    SaveName = '/Cur_Vel_AllSubj';
    MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};

    subplot(2,1,1)
    hold on
    X = 1:4;
    CurAll = [];
    for iSubj = 1:SubjSize
        CurStats1 = DataAll1(iSubj).sbd.CurStatsVel;
        CurAll(iSubj,:) = CurStats1(1,:);
        errorbar(X, CurStats1(1,CondIComp(1,:)), CurStats1(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
        errorbar(X, CurStats1(1,CondIComp(2,:)), CurStats1(2,CondIComp(2,:)),'LineStyle',':',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    CurAveAll = mean(CurAll);
    CurSEAll = std(CurAll)/sqrt(SubjSize);
    a = errorbar(X, CurAveAll(CondIComp(1,:)), CurSEAll(CondIComp(1,:)),'k-','LineWidth',2);
    b = errorbar(X, CurAveAll(CondIComp(2,:)), CurSEAll(CondIComp(2,:)),'k:','LineWidth',2);
    legend([a,b],{'CCW','CW'},"AutoUpdate","off","Box","off",'FontSize',16)
    xticks(X);
    xticklabels(LegTextCombine);
    ylim(deg2rad([-15,15]));
    yticks(deg2rad(-15:15:15));
    yticklabels(-15:15:15);
    xlabel('Target Velocity, deg/s')
    ylabel('Curvature, deg')
    set(gca,'FontSize',16)
    hold off

    % CCW first
    tData = array2table(CurAll(:,CondIComp(1,:)), 'VariableNames', Speeds);
    % tSpeed = table(categorical({'Stat','S15','S30','S45'})', 'VariableNames', {'TargetSpeed'});
    rm = fitrm(tData, 'Stationary-S45 ~ 1', 'WithinDesign', tSpeed);
    % Run the ANOVA
    tbl = ranova(rm, 'WithinModel', 'TargetSpeed');
    disp(tbl);
    % Run this to get the specific linear trend proof!
    % linear_weights = [-3; -1; 1; 3];
    [tbl_trend] = ranova(rm, 'WithinModel', linear_weights);
    disp(tbl_trend);
    GroupData.CurTargSpdAnova.rAnova_CCW = tbl;
    GroupData.CurTargSpdAnova.rAnova_lTrend_CCW = tbl_trend;

    % CW first
    tData = array2table(CurAll(:,CondIComp(2,:)), 'VariableNames', Speeds);
    % tSpeed = table(categorical({'Stat','S15','S30','S45'})', 'VariableNames', {'TargetSpeed'});
    rm = fitrm(tData, 'Stationary-S45 ~ 1', 'WithinDesign', tSpeed);
    % Run the ANOVA
    tbl = ranova(rm, 'WithinModel', 'TargetSpeed');
    disp(tbl);
    % Run this to get the specific linear trend proof!
    % linear_weights = [-3; -1; 1; 3];
    [tbl_trend] = ranova(rm, 'WithinModel', linear_weights);
    disp(tbl_trend);
    GroupData.CurTargSpdAnova.rAnova_CW = tbl;
    GroupData.CurTargSpdAnova.rAnova_lTrend_CW = tbl_trend;

    GroupData.CurTargSpdAnova.AveAll = CurAveAll;
    GroupData.CurTargSpdAnova.SEAll = CurSEAll;

    subplot(2,1,2)
    hold on
    X = 1:4;
    CurAll = [];
    for iSubj = 1:SubjSize
        CurStats2 = DataAll1(iSubj).sbd.CurStatsSpd;
        CurAll(iSubj,:) = CurStats2(1,:);
        errorbar(X, CurStats2(1,CondIComp(1,:)), CurStats2(2,CondIComp(1,:)),'LineStyle','-',...
            'LineWidth',1,'Color',[0.8 0.8 0.8],'Marker', MarkType{iSubj})
    end
    CurAveAll = mean(CurAll);
    CurSEAll = std(CurAll)/sqrt(SubjSize);
    errorbar(X, CurAveAll(CondIComp(1,:)), CurSEAll(CondIComp(1,:)),'k-','LineWidth',2)
    hold off
    xticks(X);
    xticklabels(LegTextCombine);
    ylim(deg2rad([-15,15]));
    yticks(deg2rad(-15:15:15));
    yticklabels(-15:15:15);
    xlabel('Target Velocity, deg/s')
    ylabel('Curvature, deg')
    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

% Curvature need to do more ana