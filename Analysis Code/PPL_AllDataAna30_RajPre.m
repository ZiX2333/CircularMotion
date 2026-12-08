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
% Adjusted on Sep 26 2026
%   Figures Raj required for his presentation.. I hate the world why there
%   are so many figures??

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


%% 1. The Original Amplitude error, per velocity

winSize = pi/4.5; %pi/6: 30°, pi/4: 45° 
stepSize = pi/90; % pi/20: 9°, pi/90: 2°
%stepSize = pi/36; %stepSize = pi/20; 
winRange = [0,2*pi];

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);

    % create a table to save data
    numRows = 7; varNames = {'Condi','datas1','XV','YV','XAve','YAve','YStd','YBoots','YShuffS'};
    varTypes = {'double','cell','cell','cell','cell','cell','cell','cell','cell'};
    % 30 means window size, 2 means step size
    AmpErrTargVelT_40_2 = table('Size',[numRows,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);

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

        % take the x and y
        XV = sbd.TarEnd2EAngWrap(datas1);
        YV = sbd.SacAmpErr1(datas1);

        % plot the x and y
        scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

        % do the moving average
        [XAve, YAve, YStd] = F_CartScaSlidWin_PolData1(winSize,stepSize,XV',YV',winRange);

        %%%%% plot the bootstrap moving average %%%%%
        ReTime = 1000;
        [YBoots, ~] = F_CartPlot_BootS_CartMean(XV,YV,ReTime,winSize,stepSize,winRange);
        YAveBoots = YBoots.SampYAveAve;
        YAveBootsAll = YBoots.SampYAve;
        YAveUCI95Boots = YBoots.SampYUCI95Ave;
        YAveLCI95Boots = YBoots.SampYLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(XAve,YAveBoots,[YAveLCI95Boots;YAveUCI95Boots]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.7,'EdgeColor','none')

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim(ylimAmpErrOri)

        title(LegText{iCond});
        if iCond == 1
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Amp Error, °')
        end
        set(gca,'Fontsize',16)

        % save data for each condition
        AmpErrTargVelT_40_2.Condi(iCond) = iCond;
        AmpErrTargVelT_40_2.datas1(iCond) = {datas1};
        AmpErrTargVelT_40_2.XV(iCond) = {XV};
        AmpErrTargVelT_40_2.YV(iCond) = {YV};
        AmpErrTargVelT_40_2.XAve(iCond) = {XAve};
        AmpErrTargVelT_40_2.YAve(iCond) = {YAve};
        AmpErrTargVelT_40_2.YStd(iCond) = {YStd};
        AmpErrTargVelT_40_2.YBoots(iCond) = {YBoots};
        % AmpErrTargVelT_40_2.YShuffS(iCond) = {YShuffS};
    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.AmpErrTargVelT_40_2 = AmpErrTargVelT_40_2;

    % % save figure
    savefig(gcf,[ResultDir,'AmpErr_Targ_Vel_40_2_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Vel_40_2_',PartInfo.Names{iSubj},'.png'])
end

%% 2. The Original direction error, sinewave and FT fit, per velocity

winSize = pi/4.5; %pi/6: 30°, pi/4: 45° 
stepSize = pi/90; % pi/20: 9°, pi/90: 2°
%stepSize = pi/36; %stepSize = pi/20; 
winRange = [0,2*pi];

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);

    % create a table to save data
    numRows = 7; varNames = {'Condi','datas1','XV','YV','XAve','YAve','YStd','YBoots','sinParams'};
    varTypes = {'double','cell','cell','cell','cell','cell','cell','cell','cell'};
    % 30 means window size, 2 means step size
    DirErrTargVelT_40_2 = table('Size',[numRows,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);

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

        % take the x and y
        XV = sbd.TarEnd2EAngWrapflip(datas1);
        YV = sbd.SacEndErrAng2ESign(datas1);

        % need to flip the sign in CW condition
        if iDir == 2 && iCond == 1
            YV = -YV;
        end

        % plot the x and y
        scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

        %%%%% plot the moving average %%%%%
        % do the moving average
        [XAve, YAve, YStd] = F_CartScaSlidWin_PolData2(winSize,stepSize,XV',YV',winRange);
        % Plot the moving average results
        aa = plot(XAve, YAve, 'k--', 'LineWidth', 1.5);
        fill([XAve - YStd, fliplr(XAve + YStd)], [YAve - YStd, fliplr(YAve + YStd)],...
            colorRGB1(iCond,:), 'FaceAlpha', 0.3, 'EdgeColor', 'none');

        %%%%% plot the bootstrap moving average %%%%%
        ReTime = 1000;
        [YBootS, hl1] = F_CartPlot_BootS_CircMean(XV,YV,ReTime,winSize,stepSize,winRange);

        %%%%% plot the Fitting: sinwave fitting on mov avg %%%%%
        YAve = YBootS.SampYAveAve; YAve1 = YAve(~isnan(YAve));
        XAve1 = XAve(~isnan(YAve));
        % use the circular sin fit instead of
        [SineParams, ~] = F_circsinfit(XAve1,YAve1,1:5);
        % plot the sinewave results
        Xfit = 0:stepSize:2*pi;
        Yfit = SineParams(1)+SineParams(2)*sin(SineParams(3)*Xfit+SineParams(4));
        bb = plot(Xfit,Yfit,'k:', 'LineWidth', 1.5);

        %%%%% plot the Fitting: sinwave fitting on scatter points %%%%%
        % use the circular sin fit instead of
        [SineParams1, ~] = F_circsinfit(XV,YV,1:5);
        % plot the sinewave results
        Xfit = 0:stepSize:2*pi;
        Yfit = SineParams1(1)+SineParams1(2)*sin(SineParams1(3)*Xfit+SineParams1(4));
        cc = plot(Xfit,Yfit,'r:', 'LineWidth', 1.5);

        SinPara = ['y=',num2str(SineParams(1),'%.2f'),'+',num2str(SineParams(2),'%.2f'),'sin(',num2str(SineParams(3),'%.2f'),'x','+',num2str(SineParams(4),'%.2f'),')'];
        SinPara1 = ['y=',num2str(SineParams1(1),'%.2f'),'+',num2str(SineParams1(2),'%.2f'),'sin(',num2str(SineParams1(3),'%.2f'),'x','+',num2str(SineParams1(4),'%.2f'),')'];
        legend([hl1, bb, cc],{'Bootstrap',SinPara,SinPara1},'Box','on','AutoUpdate','off','FontSize',12,'Location','best')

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
        DirErrTargVelT_40_2.Condi(iCond) = iCond;
        DirErrTargVelT_40_2.datas1(iCond) = {datas1};
        DirErrTargVelT_40_2.XV(iCond) = {XV};
        DirErrTargVelT_40_2.YV(iCond) = {YV};
        DirErrTargVelT_40_2.XAve(iCond) = {XAve};
        DirErrTargVelT_40_2.YAve(iCond) = {YAve};
        DirErrTargVelT_40_2.YStd(iCond) = {YStd};
        DirErrTargVelT_40_2.YBoots(iCond) = {YBootS};
        DirErrTargVelT_40_2.sinParams_OnBootS(iCond) = {SineParams};
        DirErrTargVelT_40_2.sinParams_OnDots(iCond) = {SineParams1};

    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.DirErrTargVelT_40_2_CWFlip = DirErrTargVelT_40_2;

    % % save figure
    savefig(gcf,[ResultDir,'DirErr_Targ_Vel_40_2_CWFlip_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'DirErr_Targ_Vel_40_2_CWFlip_',PartInfo.Names{iSubj},'.png'])
end

%% Original Curvature, pervelocity
winSize = pi/4.5; %pi/6: 30°, pi/4: 45° 
stepSize = pi/90; % pi/20: 9°, pi/90: 2°
%stepSize = pi/36; %stepSize = pi/20; 
winRange = [0,2*pi];

for iSubj = 4
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);

    % create a table to save data
    numRows = 7; varNames = {'Condi','datas1','XV','YV','XAve','YAve','YStd','YBoots','sinParams'};
    varTypes = {'double','cell','cell','cell','cell','cell','cell','cell','cell'};
    % 30 means window size, 2 means step size
    CurEyeVelE_40_2 = table('Size',[numRows,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);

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

        % take the x and y
        XV = sbd.SacEnd2EAngWrapFlip(datas1); % use the eye direction as y axis
        % I have to flip on the y axis for curvature...
        YV = sbd.SacCurPara_PPD_AmpDir(datas1);

        % plot the x and y
        scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

        %%%%% plot the moving average %%%%%
        % do the moving average
        [XAve, YAve, YStd] = F_CartScaSlidWin_PolData1(winSize,stepSize,XV',YV',winRange);

        %%%%% plot the bootstrap moving average %%%%%
        ReTime = 1000; SampS = length(XV);
        YBoots = F_BootSCartSlidWin3(XV',YV',SampS,ReTime,winSize,stepSize,winRange);
        % [YBootS, ~] = F_CartPlot_BootS_CircMean(XV,YV,ReTime,winSize,stepSize,winRange);
        % XAve = YBoots{iCond}.SampXAveAve;
        YAveBoots = YBoots.SampYAveAve;
        YAveBootsAll = YBoots.SampYAve;
        YAveUCI95Boots = YBoots.SampYUCI95Ave;
        YAveLCI95Boots = YBoots.SampYLCI95Ave;

        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(XAve,YAveBoots,[YAveLCI95Boots;YAveUCI95Boots]');
        set(hl1,'color','k','LineStyle','-','LineWidth',1.5);
        set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0,'EdgeColor','none')

        %%%%% plot the Shuffle moving average
        YShuffS = F_ShuffTest1(XV',YV',ReTime,winSize,stepSize,winRange);
        YAveShuff = YShuffS.ShuffYAveAve;
        YAveShuffAll = YShuffS.ShuffYAve;
        YAveUCI95Shuff = YShuffS.ShuffYUCI95Ave;
        YAveLCI95Shuff = YShuffS.ShuffYLCI95Ave;

        % % use boundedline to plot which can also skip the nan point
        % [hl2,hp] = boundedline(XAve,YAveShuff,[YAveLCI95Shuff;YAveUCI95Shuff]');
        % set(hl2,'color','k','LineStyle','--','LineWidth',1.5);
        % set(hp,'FaceColor',[0.4 0.4 0.4],'FaceAlpha',0.5,'EdgeColor','none')

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim([-0.5,0.5])

        title(LegText{iCond});
        if iCond == 1
            xlabel('Eye Direction at Sacc End')
            ylabel('Sacc Cur')
        end
        set(gca,'Fontsize',16)

        % save data for each condition
        CurEyeVelE_40_2.Condi(iCond) = iCond;
        CurEyeVelE_40_2.datas1(iCond) = {datas1};
        CurEyeVelE_40_2.XV(iCond) = {XV};
        CurEyeVelE_40_2.YV(iCond) = {YV};
        CurEyeVelE_40_2.XAve(iCond) = {XAve};
        CurEyeVelE_40_2.YAve(iCond) = {YAve};
        CurEyeVelE_40_2.YStd(iCond) = {YStd};
        CurEyeVelE_40_2.YBoots(iCond) = {YBoots};
        CurEyeVelE_40_2.YShuffS(iCond) = {YShuffS};

    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    % DataAll1(iSubj).sbd.CurEyeVelE_40_2 = CurEyeVelE_40_2;

    % % save figure
    % savefig(gcf,[ResultDir,'Cur_Eye_Vel_40_2_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'Cur_Eye_Vel_40_2_',PartInfo.Names{iSubj},'.png'])
end