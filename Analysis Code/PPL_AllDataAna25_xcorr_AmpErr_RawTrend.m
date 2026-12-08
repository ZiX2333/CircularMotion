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
ylimAngErrOri = deg2rad([-50,50]); ylimAngErrdeMean = deg2rad([-50,50]);
ylimAngErrdeMeanCen = deg2rad([-30,30]); ylimAngErrdeMeanCenComp = deg2rad([-30,60]);

% [c,lags] = xcorr(AmpErrAveY(I), AmpErrAveY(I), 'normalized');
%         stem(lagsX,c,'color',colorRGB(iCond,:))

% result direction:
% ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Aug17_26_AmpError_Phase_Fit/';
ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Aug21_26_AmpError_Phase_Fit_NewStep/';

%% 1. The Original Amplitude error, sinewave and FT fit, per velocity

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
    AmpErrTargVelT_40_2_CWFlip = table('Size',[numRows,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);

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
        YV = sbd.SacAmpErr1(datas1);

        % plot the x and y
        scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

        %%%%% plot the moving average %%%%%
        % do the moving average
        [XAve, YAve, YStd] = F_CartScaSlidWin_PolData1(winSize,stepSize,XV',YV',winRange);
        % Plot the moving average results
        aa = plot(XAve, YAve, 'k--', 'LineWidth', 1.5);
        fill([XAve, fliplr(XAve)], [YAve - YStd, fliplr(YAve + YStd)],...
            colorRGB1(iCond,:), 'FaceAlpha', 0.3, 'EdgeColor', 'none');

        %%%%% plot the bootstrap moving average %%%%%
        ReTime = 1000;
        [YBootS, hl1] = F_CartPlot_BootS_CartMean(XV,YV,ReTime,winSize,stepSize,winRange);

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

        ylim(ylimAmpErrOri)

        title(LegText{iCond});
        if iCond == 1
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Amp Error, °')
        end
        set(gca,'Fontsize',16)

        % save data for each condition
        AmpErrTargVelT_40_2_CWFlip.Condi(iCond) = iCond;
        AmpErrTargVelT_40_2_CWFlip.datas1(iCond) = {datas1};
        AmpErrTargVelT_40_2_CWFlip.XV(iCond) = {XV};
        AmpErrTargVelT_40_2_CWFlip.YV(iCond) = {YV};
        AmpErrTargVelT_40_2_CWFlip.XAve(iCond) = {XAve};
        AmpErrTargVelT_40_2_CWFlip.YAve(iCond) = {YAve};
        AmpErrTargVelT_40_2_CWFlip.YStd(iCond) = {YStd};
        AmpErrTargVelT_40_2_CWFlip.YBoots(iCond) = {YBootS};
        AmpErrTargVelT_40_2_CWFlip.sinParams_OnBootS(iCond) = {SineParams};
        AmpErrTargVelT_40_2_CWFlip.sinParams_OnDots(iCond) = {SineParams1};

    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.AmpErrTargVelT_40_2_CWFlip = AmpErrTargVelT_40_2_CWFlip;

    % % save figure
    savefig(gcf,[ResultDir,'AmpErr_Targ_Vel_40_2_CWFlip_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Vel_40_2_CWFlip_',PartInfo.Names{iSubj},'.png'])
end

%% 1.1. The Original direction error, sinewave and FT fit, per speed
winSize = pi/4.5; %pi/6: 30°, pi/4: 45° 
stepSize = pi/90; % pi/20: 9°, pi/90: 2°
%stepSize = pi/36; %stepSize = pi/20; 
winRange = [0,2*pi];

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,854,712]);

    % create a table to save data
    numRows = 4; varNames = {'Condi','datas1','XV','YV','XAve','YAve','YStd','YBoots','sinParams'};
    varTypes = {'double','cell','cell','cell','cell','cell','cell','cell','cell'};
    % 30 means window size, 2 means step size
    AmpErrTargSpdT_40_2 = table('Size',[numRows,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);
    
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
            xline(deg2rad([0,90,180,270,360]),'k-','LineWidth', 1)
            yline(0,'k-','LineWidth', 1)

            % take the x and y
            XV = sbd.TarEnd2EAngWrapflip(datas1);
            YV = sbd.SacAmpErr1(datas1);

            % plot the x and y
            scatter(XV, YV, 'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');

            %%%%% plot the moving average %%%%%
            % do the moving average
            [XAve, YAve, YStd] = F_CartScaSlidWin_PolData1(winSize,stepSize,XV',YV',winRange);
            % Plot the moving average results
            aa = plot(XAve, YAve, 'k--', 'LineWidth', 1.5);
            fill([XAve, fliplr(XAve)], [YAve - YStd, fliplr(YAve + YStd)],...
                colorRGB1(iCond,:), 'FaceAlpha', 0.3, 'EdgeColor', 'none');

            %%%%% plot the bootstrap moving average %%%%%
            ReTime = 1000;
            [YBootS, hl1] = F_CartPlot_BootS_CartMean(XV,YV,ReTime,winSize,stepSize,winRange);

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

            ylim(ylimAmpErrOri)

            title(SpdName{iCond});
            if iCond == 1
                xlabel('Targ Direction at Sacc End, °')
                ylabel('Sacc Amp Error, °')
            end
            set(gca,'Fontsize',16)

            % save data for each condition
            AmpErrTargSpdT_40_2.Condi(iCond) = iCond;
            AmpErrTargSpdT_40_2.datas1(iCond) = {datas1};
            AmpErrTargSpdT_40_2.XV(iCond) = {XV};
            AmpErrTargSpdT_40_2.YV(iCond) = {YV};
            AmpErrTargSpdT_40_2.XAve(iCond) = {XAve};
            AmpErrTargSpdT_40_2.YAve(iCond) = {YAve};
            AmpErrTargSpdT_40_2.YStd(iCond) = {YStd};
            AmpErrTargSpdT_40_2.YBoots(iCond) = {YBootS};
            AmpErrTargSpdT_40_2.sinParams_OnBootS(iCond) = {SineParams};
            AmpErrTargSpdT_40_2.sinParams_OnDots(iCond) = {SineParams1};

        end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2 = AmpErrTargSpdT_40_2;
    % 
    % % save figure
    savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_40_2_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_40_2_',PartInfo.Names{iSubj},'.png'])
end

%% 1.2 proove that I can combine CCW and flipped CW
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

t = tiledlayout('flow');

XAve = DataAll1(iSubj).sbd.AmpErrTargVelT_40_2_CWFlip.XAve{1};
YBootsAllAveCCW = zeros(4,length(XAve));
YBootsAllStdCCW = zeros(4,length(XAve));
YBootsAllAveflipCW = zeros(4,length(XAve));
YBootsAllStdflipCW = zeros(4,length(XAve));

for iCond = CondIComp(1,2:end)
    nexttile
    % insert the data
    YBootsAllCCW = zeros(SubjSize,length(XAve));
    YBootsAllflipCW = zeros(SubjSize,length(XAve));
    hold on
    for iSubj = 1:SubjSize
        AmpErrTargVelT_40_2_CWFlip = DataAll1(iSubj).sbd.AmpErrTargVelT_40_2_CWFlip;
        % plot the CCW
        YBootsAllCCW(iSubj,:) = AmpErrTargVelT_40_2_CWFlip.YBoots{iCond}.SampYAveAve;
        plot(XAve,YBootsAllCCW(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
        % plot the flipped CW
        YBootsAllflipCW(iSubj,:) = AmpErrTargVelT_40_2_CWFlip.YBoots{iCond+3}.SampYAveAve;
        plot(XAve,YBootsAllflipCW(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','--','LineWidth',1)
    
    end
    YBootsAllAveCCW(iCond,:) = mean(YBootsAllCCW,'omitmissing');
    YBootsAllStdCCW(iCond,:) = std(YBootsAllCCW,'omitmissing');

    YBootsAllAveflipCW(iCond,:) = mean(YBootsAllflipCW,'omitmissing');
    YBootsAllStdflipCW(iCond,:) = std(YBootsAllflipCW,'omitmissing');

    %%%%% plot the average Amp Error %%%%%
    % use boundedline to plot which can also skip the nan point
    % plot the CCW
    [hl1,hp] = boundedline(XAve,YBootsAllAveCCW(iCond,:),YBootsAllStdCCW(iCond,:));
    set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

    % plot the flipped CW
    [hl2,hp] = boundedline(XAve,YBootsAllAveflipCW(iCond,:),YBootsAllStdflipCW(iCond,:));
    set(hl2,'color','k','LineStyle','--','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

    % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
    [clusters, p_values, ~, ~ ] = permutest_omitNan(YBootsAllCCW, YBootsAllflipCW,'true', 0.05, 1000, 'true');
    F_CartPlotSigBar_Cluster(clusters, XAve, p_values, 0.05, deg2rad(35));
    hold off

    legend([hl1,hl2],{'CCW','flipped CW'},'Box','on','AutoUpdate','off','FontSize',12,'Location','best')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim(ylimAmpErrOri)

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    if iCond == 2
        xlabel('Targ Dir at Sacc End, deg')
        ylabel('Amp Error, deg')
    end

    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)

    GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.clusters{iCond} = clusters;
    GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.p_values{iCond} = p_values;

end

savefig(gcf,[ResultDir,'AmpErr_Targ_Vel_CCW_fCW_40_2_','.fig']);
savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Vel_CCW_fCW_40_2_','.png'])

GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.XAve = XAve;
GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.YBootsAllCCW = YBootsAllCCW;
GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.YBootsAllflipCW = YBootsAllflipCW;
GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.YBootsAllAveCCW = YBootsAllAveCCW;
GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.YBootsAllStdCCW = YBootsAllStdCCW;
GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.YBootsAllAveflipCW = YBootsAllAveflipCW;
GroupData.AmpErrTargVelTAvg_CCW_fCW_40_2.YBootsAllStdflipCW = YBootsAllStdflipCW;



%% 2. The direction error, cross correlation, per speed
for iSubj = 1:SubjSize
    % CCW and CW seperately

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

    for iCond = 2:4
        iSubFig = iSubFig+1;
        % take the moving condition data
        XV = sbd.AmpErrTargSpdT_40_2.XV{iCond};
        YV = sbd.AmpErrTargSpdT_40_2.YV{iCond};
        XAve = sbd.AmpErrTargSpdT_40_2.XAve{iCond};
        YAve = sbd.AmpErrTargSpdT_40_2.YAve{iCond};
        YBoots = sbd.AmpErrTargSpdT_40_2.YBoots{iCond}.SampYAveAve;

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
        plot(XAve,YBoots,'k-','LineWidth',2)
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
        % have to remove the nan ones
        XAve(isnan(YBoots)) = [];
        YBootssta(isnan(YBoots)) = [];
        YBoots(isnan(YBoots)) = [];

        subplot(2,3,iSubFig+3);
        hold on
        lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
        lagsX = [-fliplr(lagsX),0,lagsX];

        YBootsDeMean = YBoots - mean(YBoots);
        YBootsstaDeMean = YBootssta - mean(YBootssta);
        % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
        [r, p, ~] = circxcorr(YBootsDeMean, YBootsstaDeMean, length(XAve)-1, 'loop');
        % [r,~] = cxcorr(YBootsDeMean,YBootsstaDeMean);
        stem(lagsX,r,'color',colorRGB(iCond,:))
        
        % mark the peak r and where the c is
        % find the local peak of r and also state the p value related to this peak
        [rmaxs, lagsXmaxs] = findpeaks(r,lagsX,'MinPeakDistance', deg2rad(10));
        % only cares about the positive relationship
        lagsXmaxs(rmaxs<0) = []; rmaxs(rmaxs<0) = [];
        % find the p value related to this peak
        [~,Loc] = ismember(lagsX,lagsXmaxs); Loc = Loc>0;
        pmaxs = p(Loc); 
        % exclude the condition where p > 0.05
        lagsXmaxs(pmaxs > 0.05) = []; rmaxs(pmaxs>0.05) = []; pmaxs(pmaxs>0.05) = [];
        pmaxs1 = cellstr(num2str(pmaxs,'%.2f'));
        % mark and write the p value on it
        scatter(lagsXmaxs,rmaxs+0.1,60,[0.5 0.5 0.5],'filled','v')
        text(lagsXmaxs+0.2,rmaxs+0.1,pmaxs1)
        % mark the closet peak close  to zero
        [~,Idx_Close0] = min(abs(lagsXmaxs));
        rmax = rmaxs(Idx_Close0);
        lagsXmax = lagsXmaxs(Idx_Close0);
        pmax = pmaxs(Idx_Close0);
        xline(lagsXmax,'k-','LineWidth',1.5)
        text(deg2rad(190),-0.6,{['r=',num2str(rmax,'%.2f')],['lags=',num2str(rad2deg(lagsXmax),'%.2f')],...
            ['p=',num2str(pmax,'%.2f')]},'FontSize',13);
        % text(deg2rad(190),-0.6,{['r=',num2str(rmax,'%.2f')],['lags=',num2str(rad2deg(lagsXmax),'%.2f')]},'FontSize',13);
        hold off
        xticks(deg2rad(-360:90:360))
        xticklabels(-360:90:360)
        ylim([-1,1])
        xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
        if iCond == 2 || iCond == 5
            xlabel('Phase Shift')
            % ylabel('r, normalized xcorr')
            ylabel('r, cxcorr')
        end
        set(gca,'Fontsize',16)
        % 
        % save the data into sbd.AmpErrTargSpdT_40_2
        sbd.AmpErrTargSpdT_40_2.lagsX_cxr{iCond} = lagsX;
        sbd.AmpErrTargSpdT_40_2.xcorrR_cxr{iCond} = r;
        sbd.AmpErrTargSpdT_40_2.p_cxr{iCond} = p;
        sbd.AmpErrTargSpdT_40_2.rmaxs_cxr{iCond} = rmaxs;
        sbd.AmpErrTargSpdT_40_2.lagsXmaxs_cxr{iCond} = lagsXmaxs;
        sbd.AmpErrTargSpdT_40_2.pmaxs_cxr{iCond} = pmaxs;
        sbd.AmpErrTargSpdT_40_2.maxlagsX_cxr(iCond) = lagsXmax;
        sbd.AmpErrTargSpdT_40_2.rmax_cxr(iCond) = rmax;
        sbd.AmpErrTargSpdT_40_2.pmax_cxr(iCond) = pmax;

    end
    sgtitle(PartInfo.Names{iSubj})

    DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2 = sbd.AmpErrTargSpdT_40_2;

    % save this figure: phase shift from 
    savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_Circxcorr_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_Circxcorr_',PartInfo.Names{iSubj},'.png'])

end

%% 3. Amp Error, offset, amplitude, frequency, phase shift, per speed
% numRows = SubjSize; varNames = {'SinFit_Offset','SinFit_amp','SinFit_f','SinFit_PhiS','XCorr_PhiS'};
% varTypes = {'cell','cell','cell','cell','cell'};
% AmpErrTargSpdTAll_40_2 = table('Size',[SubjSize,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);

for iSubj = 6
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[49,62,992,810]);

    AmpErrTargSpdT_40_2 = DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2;

    % compare offset first
    subplot(2,2,1)
    SinFit_Offset = zeros(1,4); % only check 'CCW'
    for iCond = 1:4
        SinFit_Offset(iCond) = AmpErrTargSpdT_40_2.sinParams_OnBootS{iCond}(1);
    end
    % plot the CCW
    hold on
    % plot(1:4,SinFit_Offset(1,:),'k-','LineWidth',2)
    % mark different speed
    scatter(1:4, SinFit_Offset(1,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
    hold off
    xticks(1:4)
    xticklabels(SpdName)
    xlabel('Speed')
    ylabel('Offset, °')
    ylim(deg2rad([-20,20]))
    yticks(deg2rad(-20:10:20))
    yticklabels(-20:10:20)
    title('SinFit Offset')
    set(gca,'FontSize',16)
    axis square

    % compare amplitude 
    subplot(2,2,2)
    SinFit_amp = zeros(1,4); % first row CCW, second row CW
    for iCond = 1:4
        SinFit_amp(iCond) = AmpErrTargSpdT_40_2.sinParams_OnBootS{iCond}(2);
    end
    % plot the CCW
    hold on
    % plot(1:4,SinFit_amp(1,:),'k-','LineWidth',2)
    % mark different speed
    scatter(1:4, SinFit_amp(1,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
    hold off
    xticks(1:4)
    xticklabels(SpdName)
    xlabel('Speed')
    ylabel('Amplitdue')
    ylim([0,0.5])
    title('SinFit Amp')
    set(gca,'FontSize',16)
    axis square

    % compare frequency 
    subplot(2,2,3)
    SinFit_f = zeros(1,4); % first row CCW, second row CW
    for iCond = 1:4
        SinFit_f(iCond) = AmpErrTargSpdT_40_2.sinParams_OnBootS{iCond}(3);
    end
    % plot the CCW
    hold on
    % mark different speed
    scatter(1:4, SinFit_f(1,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
    hold off
    xticks(1:4)
    xticklabels(SpdName)
    xlabel('Speed')
    ylabel('Frequency')
    ylim([0,3])
    title('SinFit f')
    set(gca,'FontSize',16)
    axis square

    % compare Phase shift 
    subplot(2,2,4)
    SinFit_PhiS = zeros(1,4); % first row CCW, second row CW
    XCorr_PhiS = zeros(1,4);
    for iCond = 1:4
        SinFit_PhiS(iCond) = AmpErrTargSpdT_40_2.sinParams_OnBootS{iCond}(4);
    end
    SinFit_PhiS = wrapToPi(SinFit_PhiS - SinFit_PhiS(1));
    XCorr_PhiS = wrapToPi([0,[AmpErrTargSpdT_40_2.maxlagsX_cxr(2:4)]']);
    % plot the CCW
    hold on
    % mark different speed
    s1 = scatter(1:4, SinFit_PhiS(1,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none');
    s2 = scatter(1:4, XCorr_PhiS(1,:),80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2);
    hold off
    legend([s1,s2],{'SinFit','XCorr'},'Box','off','AutoUpdate','off','FontSize',15,'NumColumns',2);
    xticks(1:4)
    xticklabels(SpdName)
    xlabel('Speed')
    ylabel('Phase Shift, °')
    ylim(deg2rad([-180,180]))
    yticks(deg2rad(-180:30:180))
    yticklabels(-180:30:180)
    title('Phase Shift')
    set(gca,'FontSize',16)
    axis square

    sgtitle(PartInfo.Names{iSubj})
    
    % save data
    AmpErrTargSpdTAll_40_2.SinFit_Offset{iSubj} = SinFit_Offset;
    AmpErrTargSpdTAll_40_2.SinFit_amp{iSubj} = SinFit_amp;
    AmpErrTargSpdTAll_40_2.SinFit_f{iSubj} = SinFit_f;
    AmpErrTargSpdTAll_40_2.SinFit_PhiS{iSubj} = SinFit_PhiS;
    AmpErrTargSpdTAll_40_2.XCorr_PhiS{iSubj} = XCorr_PhiS;

    % save this figure: phase shift from 
    savefig(gcf,[ResultDir,'AmpErr_Targ_Vel_Param_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Vel_Param_',PartInfo.Names{iSubj},'.png']);

end
GroupData.AmpErrTargSpdTAll_40_2 = AmpErrTargSpdTAll_40_2;

%% 4. Amp Error, all participants, sinFit
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

t = tiledlayout('flow');

XAve = DataAll1(1).sbd.AmpErrTargSpdT_40_2.XAve{1};
YBootsAllAve = zeros(height(DataAll1(1).sbd.AmpErrTargSpdT_40_2),length(XAve));
YBootsAllStd = zeros(height(DataAll1(1).sbd.AmpErrTargSpdT_40_2),length(XAve));

for iCond = CondIComp(1,1:end)
    nexttile
    % insert the data
    YBootsAll = zeros(SubjSize,length(XAve));
    hold on

    for iSubj = 1:SubjSize
        AmpErrTargSpdT_40_2 = DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2;
        YBootsAll(iSubj,:) = AmpErrTargSpdT_40_2.YBoots{iCond}.SampYAveAve;
        plot(XAve,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
    end
    YBootsAllAve(iCond,:) = mean(YBootsAll);
    YBootsAllStd(iCond,:) = std(YBootsAll);

    %%%%% plot the average Amp Error %%%%%
    % use boundedline to plot which can also skip the nan point
    [hl1,hp] = boundedline(XAve,YBootsAllAve(iCond,:),YBootsAllStd(iCond,:));
    set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

    %%%%% fit the sinFit %%%%%
    % SineParams = sineFit(XAve,YBootsAllAve(iCondi,:),0);
    [SineParams, ~] = F_circsinfit(XAve,YBootsAllAve(iCond,:),1:5);
    % plot the sinewave results
    Xfit = 0:stepSize:2*pi;
    Yfit = SineParams(1)+SineParams(2)*sin(SineParams(3)*Xfit+SineParams(4));
    hl2 = plot(Xfit,Yfit,'k--', 'LineWidth', 2.5);

    SinPara = ['y=',num2str(SineParams(1),'%.2f'),'+',num2str(SineParams(2),'%.2f'),'sin(',num2str(SineParams(3),'%.2f'),'x','+',num2str(SineParams(4),'%.2f'),')'];
    legend(hl2,SinPara,'Box','on','AutoUpdate','off','FontSize',12,'Location','best')

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([-5,5])

    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    yline(0,'k:','LineWidth', 1.5)
    hold off

    if iCond == 1
        xlabel('Targ Dir at Sacc End, deg')
        ylabel('Amp Error, deg')
    end

    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)

    GroupData.AmpErrTargSpdTAvg_40_2.SineParams{iCond} = SineParams;
end

savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_AllCondi_40_2_','.fig']);
savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_AllCondi_40_2_','.png'])

GroupData.AmpErrTargSpdTAvg_40_2.XAve = XAve;
GroupData.AmpErrTargSpdTAvg_40_2.YBootsAll = YBootsAll;
GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllAve = YBootsAllAve;
GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllStd = YBootsAllStd;

%% 5. Amp Err, All Participants, circ xcorr
iCond = 0;

XAve = GroupData.AmpErrTargSpdTAvg_40_2.XAve;
YBootsAllAve = GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllAve;
YBootsAllStd = GroupData.AmpErrTargSpdTAvg_40_2.YBootsAllStd;

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);
iSubFig = 0;

YBootsAllAveSta = YBootsAllAve(1,:);
YBootsAllStdSta = YBootsAllStd(1,:);

for iCond = CondIComp(1,2:end)
    iSubFig = iSubFig+1;

    %%%%% plot the average Amp Error %%%%%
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

    legend([hl1,hl2],{LegText{1},LegText{iCond}},'Box','Off','AutoUpdate','off','FontSize',15)

    title(LegText{iCond},'FontWeight','normal');
    if iCond == 2 || iCond == 5
        xlabel('Targ Direction at Sacc End, °')
        ylabel('Sacc Amp Error, °')
    end
    set(gca,'Fontsize',16)

    %%%%% xcorr normalized one %%%%%
    % have to remove the nan ones
    subplot(2,3,iSubFig+3);
    hold on
    lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
    lagsX = [-fliplr(lagsX),0,lagsX];

    YBootsAllAveMov_DeMean = YBootsAllAve(iCond,:) - mean(YBootsAllAve(iCond,:));
    YBootsAllAveSta_DeMean = YBootsAllAveSta - mean(YBootsAllAveSta);
    % [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
    [r, p, ~] = circxcorr(YBootsAllAveMov_DeMean, YBootsAllAveSta_DeMean, length(XAve)-1, 'loop');
    stem(lagsX,r,'color',colorRGB(iCond,:))

    % mark the peak r and where the c is
    % find the local peak of r and also state the p value related to this peak
    [rmaxs, lagsXmaxs] = findpeaks(r,lagsX,'MinPeakDistance', deg2rad(10));
    % only cares about the positive relationship
    lagsXmaxs(rmaxs<0) = []; rmaxs(rmaxs<0) = [];
    % find the p value related to this peak
    [~,Loc] = ismember(lagsX,lagsXmaxs); Loc = Loc>0;
    pmaxs = p(Loc); pmaxs1 = cellstr(num2str(pmaxs,'%.2f'));
    % mark and write the p value on it
    scatter(lagsXmaxs,rmaxs+0.1,60,[0.5 0.5 0.5],'filled','v')
    text(lagsXmaxs+0.2,rmaxs+0.1,pmaxs1)
    % mark the closet peak close  to zero
    [~,Idx_Close0] = min(abs(lagsXmaxs));
    rmax = rmaxs(Idx_Close0);
    lagsXmax = lagsXmaxs(Idx_Close0);
    pmax = pmaxs(Idx_Close0);

    xline(lagsXmax,'k-','LineWidth',1.5)
    % text(deg2rad(150),0.8,{['r=',num2str(rmax,'%.2f')],['lags=',num2str(rad2deg(lagsXmax),'%.2f')]},'FontSize',15);
    text(deg2rad(190),-0.6,{['r=',num2str(rmax,'%.2f')],['lags=',num2str(rad2deg(lagsXmax),'%.2f')],...
            ['p=',num2str(pmax,'%.2f')]},'FontSize',14);
    xticks(deg2rad(-360:90:360))
    xticklabels(-360:90:360)
    ylim([-1,1])
    xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
    if iCond == 2 || iCond == 5
        xlabel('Phase Shift')
        ylabel('r, cxcorr')
    end
    set(gca,'Fontsize',16)
    hold off

    GroupData.AmpErrTargSpdTAvg_40_2.lagsX_cxr{iCond} = lagsX;
    GroupData.AmpErrTargSpdTAvg_40_2.xcorrR_cxr{iCond} = r;
    GroupData.AmpErrTargSpdTAvg_40_2.p_cxr{iCond} = p;
    GroupData.AmpErrTargSpdTAvg_40_2.rmaxs_cxr{iCond} = rmaxs;
    GroupData.AmpErrTargSpdTAvg_40_2.lagsXmaxs_cxr{iCond} = lagsXmaxs;
    GroupData.AmpErrTargSpdTAvg_40_2.pmaxs_cxr{iCond} = pmaxs;
    GroupData.AmpErrTargSpdTAvg_40_2.maxlagsX_cxr(iCond) = lagsXmax;
    GroupData.AmpErrTargSpdTAvg_40_2.rmax_cxr(iCond) = rmax;
    GroupData.AmpErrTargSpdTAvg_40_2.pmax_cxr(iCond) = pmax;
end
savefig(gcf,[ResultDir,'AmpErr_Targ_Spd_Circxcorr_All','.fig']);
savebigPNG(gcf, [ResultDir,'AmpErr_Targ_Spd_Circxcorr_All','.png']);


%% 5.1 Amp Err, All participants, phase shift across speed




%% 6. plot the sample subjects' circ_cross phaseshift and avg phaseshift
% numRows = SubjSize; varNames = {'SinFit_Offset','SinFit_amp','SinFit_f','SinFit_PhiS','XCorr_PhiS'};
% varTypes = {'cell','cell','cell','cell','cell'};
% AmpErrTargSpdTAll_40_2 = table('Size',[SubjSize,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);
% 
% for iSubj = 1:13
%     AmpErrTargSpdT_40_2 = DataAll1(iSubj).sbd.AmpErrTargSpdT_40_2;
%     XCorr_PhiS = wrapToPi([0,[AmpErrTargSpdT_40_2.maxlagsX_cxr(2:4)]']);
%     AmpErrTargSpdTAll_40_2.XCorr_PhiS{iSubj} = XCorr_PhiS;
% end
% GroupData.AmpErrTargSpdTAll_40_2 = AmpErrTargSpdTAll_40_2;

iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,854,712]);

subplot(1,2,1)

AmpErrTargSpdTAll_40_2 = GroupData.AmpErrTargSpdTAll_40_2;

Circxc_PhiS_All = cell2mat(AmpErrTargSpdTAll_40_2.XCorr_PhiS);
Circxc_PhiS_All_Avg = circ_mean(Circxc_PhiS_All);
Circxc_PhiS_All_Std = circ_std(Circxc_PhiS_All);

Circxcorr_PhiS = GroupData.AmpErrTargSpdTAvg_40_2.maxlagsX_cxr;

hold on

scatter(repmat([1 2 3],height(Circxc_PhiS_All),1),Circxc_PhiS_All(:,2:4),...
    36, colorRGB1(2:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none');

errorbar([1 2 3], Circxc_PhiS_All_Avg(2:4), Circxc_PhiS_All_Std(2:4),'vertical','LineStyle','-',...
    'Color',[0.5 0.5 0.5],'LineWidth',1);

scatter([1 2 3],Circxc_PhiS_All_Avg(2:4),50, colorRGB(2:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','k');

scatter(1:3,Circxcorr_PhiS(2:4),150, colorRGB2(2:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2);

hold off

% use linear regression?
yy = [Circxc_PhiS_All(:,2);Circxc_PhiS_All(:,3);Circxc_PhiS_All(:,4)];
xx =  [ones(numel(Circxc_PhiS_All(:,2)),1); 2*ones(numel(Circxc_PhiS_All(:,3)),1); 3*ones(numel(Circxc_PhiS_All(:,4)),1)];
mdl1 = fitlm(xx,yy);


xlim([0.7, 3.3]);
ylim([-pi,pi])
xticks([1 2 3])
xticklabels(SpdName(2:4))
xlabel('Speed')
ylabel('Phase Shift from stationary')
title('Keep Outliers')
ylim(deg2rad([-180,180]))
yticks(deg2rad(-180:60:180))
yticklabels(-180:60:180)

axis square

set(gca,'fontsize',15)

subplot(1,2,2)

% try to remove the outliers
Circxc_PhiS_All_Outlier = isoutlier(Circxc_PhiS_All);
Circxc_PhiS_All_NoOl = Circxc_PhiS_All;
Circxc_PhiS_All_NoOl(Circxc_PhiS_All_Outlier) = nan;
Circxc_PhiS_All_NoOl_Avg = circ_mean_nan(Circxc_PhiS_All_NoOl);
Circxc_PhiS_All_NoOl_Std = circ_std_nan(Circxc_PhiS_All_NoOl);
hold on

scatter(repmat([1 2 3],height(Circxc_PhiS_All),1),Circxc_PhiS_All(:,2:4),...
    36, repmat([0.6 0.6 0.6],3,1),'MarkerFaceColor','flat','MarkerEdgeColor','none');

% mark the outlier
scatter(repmat([1 2 3],height(Circxc_PhiS_All),1),Circxc_PhiS_All_NoOl(:,2:4),...
    36, colorRGB1(2:4,:) ,'MarkerFaceColor','flat','MarkerEdgeColor','none');

errorbar([1 2 3], Circxc_PhiS_All_NoOl_Avg(2:4), Circxc_PhiS_All_NoOl_Std(2:4),'vertical','LineStyle','-',...
    'Color',[0.5 0.5 0.5],'LineWidth',1);

scatter([1 2 3],Circxc_PhiS_All_NoOl_Avg(2:4),50, colorRGB(2:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','k');

scatter(1:3,Circxcorr_PhiS(2:4),150, colorRGB2(2:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2);

hold off

xlim([0.7, 3.3]);
ylim([-pi,pi])
xticks([1 2 3])
xticklabels(SpdName(2:4))
xlabel('Speed')
ylabel('Phase Shift from stationary')
title('Remove Outliers')
ylim(deg2rad([-180,180]))
yticks(deg2rad(-180:60:180))
yticklabels(-180:60:180)

axis square

% use linear regression?
yy = [Circxc_PhiS_All_NoOl(:,2);Circxc_PhiS_All_NoOl(:,3);Circxc_PhiS_All_NoOl(:,4)];
xx =  [ones(numel(Circxc_PhiS_All_NoOl(:,2)),1); 2*ones(numel(Circxc_PhiS_All_NoOl(:,3)),1); 3*ones(numel(Circxc_PhiS_All_NoOl(:,4)),1)];
mdl2 = fitlm(xx,yy);

set(gca,'fontsize',15)


%% 6, plot the polar version
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[31,228,1486,712]);

TV = mod(GroupData.AmpErrTarVel.XAve + pi/2, 2*pi);
TV = [TV,TV(1)];

iCond = 0;
subplot(1,2,iDir)
for iCond = CondIComp(iDir,1:end)
    iCond = iCond+1;
    % plot the result saved above
    RV = [GroupData.AmpErrTarVel.YBootsAllAve(iCond,:),GroupData.AmpErrTarVel.YBootsAllAve(iCond,1)];
    yoffset = GroupData.AmpErrTarVel.SineParams{iCond}(1);
    % RV = RV-yoffset;

    % plot the first fline
    polarplot(TV,RV,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
    hold on

    % plot the reference line
    lagsXmax = GroupData.AmpErrTarVel.maxlagsX(iCond);
    lagsXmaxV = lagsXmax+pi/2;
    lagsXmaxH = lagsXmaxV+pi/2;
    polarplot([lagsXmaxV,lagsXmaxV+pi],[2,2],'Color',colorRGB(iCond,:),'LineStyle','--','LineWidth',1.5);
    polarplot([lagsXmaxH,lagsXmaxH+pi],[2,2],'Color',colorRGB(iCond,:),'LineStyle','--','LineWidth',1.5);

end

polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)

hold off

rlim(deg2rad([-15,15]));
rticks(deg2rad([-10,0,10]))
rticklabels({'-10°','0°','10°'})

title(CondICompName{iDir},'FontWeight','normal')
set(gca,'FontSize',16)


%% 8 KDE, saccade end direction, all participants in cartesian
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);

t = tiledlayout('flow');

for iCond = CondI
    nexttile
    if iCond == 5
        set(gca, 'Visible', 'off'); % This hides the (2,1) tile
        nexttile; % This creates the (2,1) tile
    end

    % plot the xline and yline
    hold on

    % take the vfPDFSamples but make it start from vertical up
    [XV, I] = sort(mod(DataAll1(1).sbd.vfPDFSamples-pi/2,pi*2));
    XVAll = repmat(XV,SubjSize,1);
    YVAll = zeros(size(XVAll));
    YVAll1 = zeros(size(XVAll));
    % get each participants KDE and plot
    for iSubj = 1:SubjSize
        sbd = DataAll1(iSubj).sbd;
        YV = sbd.vfEstimateEyeEnd(iCond,I);
        YVAll(iSubj,:) = YV;

        YV1 = sbd.vfEstimateEyeEnd(iCond,:);
        YVAll1(iSubj,:) = YV1;
    end

    % plot individual subjects
    plot(XVAll',YVAll','color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)

    % get the average across subject and plot the averaged
    YVAvg = mean(YVAll); % Calculate the average KDE across subjects
    % Calculate the standard deviation for the KDE across subjects
    YVStd = std(YVAll);

    YVAvg1 = mean(YVAll1);
    YVStd1 = std(YVAll1);

    % plot(XV, YVAvg, 'Color', 'k', 'LineWidth', 2, 'LineStyle', '-'); % Plot the average KDE
    [hl1,hp] = boundedline(XV,YVAvg,YVStd);
    set(hl1,'color','k','LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.3,'EdgeColor','none')

    UniEst = circ_ksdensity(0:deg2rad(1):(2*pi-deg2rad(1)), 0:0.01:2*pi, [0, 2*pi], fSigma);
    plot(0:0.01:2*pi,UniEst,'k:','LineWidth', 1.5)

    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))

    ylim([0,0.5])


    xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
    hold off

    if iCond == 1
        xlabel('Eye Dir at Sacc End, deg')
        ylabel('Sacc Density')
    end

    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)
    
    GroupData.KDEEyeEndVel.vfEstimateEyeEnd_All_Wrap{iCond} = YVAll;
    GroupData.KDEEyeEndVel.vfEstimateEyeEnd_AllAve_Wrap(iCond,:) = YVAvg;
    GroupData.KDEEyeEndVel.vfEstimateEyeEnd_AllStd_Wrap(iCond,:) = YVStd;
    GroupData.KDEEyeEndVel.vfEstimateEyeEnd_All{iCond} = YVAll1;
    GroupData.KDEEyeEndVel.vfEstimateEyeEnd_AllAve(iCond,:) = YVAvg1;
    GroupData.KDEEyeEndVel.vfEstimateEyeEnd_AllStd(iCond,:) = YVStd1;
end
GroupData.KDEEyeEndVel.vfPDFSamples_Wrap = XV;
GroupData.KDEEyeEndVel.vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;

%% 9. KDE, All Prticipants, XCorr

XAve = GroupData.KDEEyeEndVel.vfPDFSamples_Wrap;
YAllAve = GroupData.KDEEyeEndVel.vfEstimateEyeEnd_AllAve_Wrap;
YAllStd = GroupData.KDEEyeEndVel.vfEstimateEyeEnd_AllStd_Wrap;

for iDir = 1:2
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);
    iSubFig = 0;

    YAllAveSta = YAllAve(1,:);
    YAllStdSta = YAllStd(1,:);

    for iCond = CondIComp(iDir,2:end)
        iSubFig = iSubFig+1;

        %%%%% plot the average Amp Error %%%%%
        subplot(2,3,iSubFig)
        hold on
        % use boundedline to plot which can also skip the nan point
        % plot stationary condition
        [hl1,hp] = boundedline(XAve,YAllAveSta,YAllStdSta);
        set(hl1,'color',colorRGB2(1,:),'LineStyle','-','LineWidth',2);
        set(hp,'FaceColor',colorRGB2(1,:),'FaceAlpha',0.3,'EdgeColor','none')

        [hl2,hp] = boundedline(XAve,YAllAve(iCond,:),YAllStd(iCond,:));
        set(hl2,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))

        ylim([0,0.3])

        xline(deg2rad([0,90,180,270,360]),'k:','LineWidth', 1.5)
        hold off

        legend([hl1,hl2],{LegText{1},LegText{iCond}},'Box','Off','AutoUpdate','off','FontSize',15)

        title(LegText{iCond},'FontWeight','normal');
        if iCond == 2 || iCond == 5
            xlabel('Eye Direction at Sacc End, °')
            ylabel('Sacc Density, °')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        % have to remove the nan ones
        subplot(2,3,iSubFig+3);
        lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
        lagsX = [-fliplr(lagsX),0,lagsX];

        YAllAveMovDeMean = YAllAve(iCond,:) - mean(YAllAve(iCond,:));
        YAllAveStaDeMean = YAllAveSta - mean(YAllAveSta);

        [r,~] = xcorr(YAllAveMovDeMean,YAllAveStaDeMean,'Normalized');

        stem(lagsX,r,'color',colorRGB(iCond,:))
        % mark the peak r and where the c is
        rmax = max(r);
        lagsXmax = lagsX(r == rmax);
        xline(lagsX(r==max(r)),'k-','LineWidth',1.5)
        text(deg2rad(150),0.8,{['r=',num2str(rmax,'%.2f')],['lags=',num2str(rad2deg(lagsXmax),'%.2f')]},...
            'FontSize',15);
        xticks(deg2rad(-360:90:360))
        xticklabels(-360:90:360)
        ylim([-1,1])
        xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
        if iCond == 2 || iCond == 5
            xlabel('Phase Shift')
            ylabel('r, normalized xcorr')
        end
        set(gca,'Fontsize',16)

        GroupData.KDEEyeEndVel.lagsX{iCond} = lagsX;
        GroupData.KDEEyeEndVel.xcorrR{iCond} = r;
        GroupData.KDEEyeEndVel.maxlagsX(iCond) = lagsXmax;
        GroupData.KDEEyeEndVel.rmax(iCond) = rmax;
    end
    % savefig(gcf,[ResultDir,'KDE_EyeEnd_Vel_Xcorr_All_',CondICompName{iDir},'.fig']);
    % savebigPNG(gcf, [ResultDir,'KDE_EyeEnd_Vel_Xcorr_All_',CondICompName{iDir},'.png']);
end


%% 10, plot the polar version, and show what the tilting looks like, in KDE
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[31,228,1486,712]);

TV = GroupData.KDEEyeEndVel.vfPDFSamples;

for iDir = 1:2
    subplot(1,2,iDir)
    for iCond = CondIComp(iDir,1:end)

        % plot the result saved above
        RV = GroupData.KDEEyeEndVel.vfEstimateEyeEnd_AllAve(iCond,:);
        % yoffset = GroupData.AmpErrTarVel.SineParams{iCondi}(1);
        % RV = RV-yoffset;

        % plot the first fline
        polarplot(TV,RV,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
        hold on

        % plot the reference line
        lagsXmax = GroupData.KDEEyeEndVel.maxlagsX(iCond);
        lagsXmaxV = lagsXmax+pi/2;
        lagsXmaxH = lagsXmaxV+pi/2;
        polarplot([lagsXmaxV,lagsXmaxV+pi],[2,2],'Color',colorRGB(iCond,:),'LineStyle','--','LineWidth',1.5);
        polarplot([lagsXmaxH,lagsXmaxH+pi],[2,2],'Color',colorRGB(iCond,:),'LineStyle','--','LineWidth',1.5);

    end

    % plot the uniform circle
    UniEst = circ_ksdensity(0:deg2rad(1):(2*pi-deg2rad(1)), 0:0.01:2*pi, [0, 2*pi], fSigma);

    polarplot(0:0.01:2*pi,UniEst,'LineStyle',':','Color','k','LineWidth',1.5)

    hold off

    rlim([0.05,0.25]);

    title(CondICompName{iDir},'FontWeight','normal')
    set(gca,'FontSize',16)
end