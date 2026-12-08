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
%   Phase analysis for kernal density and dir error and amp err (not RRE)
%   I want to re-analysis this data using a new step
%   The step in this data set is 9 deg and 45 deg window, changing a new
%   step? winSize = pi/4; stepSize = pi/20;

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
% ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Aug17_26_DirError_Phase_Fit/';
ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Aug19_26_SaccDensity_Phase/';

%% 1. The Original direction error, sinewave and FT fit, per velocity

winSize = pi/4;
stepSize = pi/20;
%stepSize = pi/36; %stepSize = pi/20; 
winRange = [0,2*pi];

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);

    % create a table to save data
    numRows = 8; varNames = {'Condi','datas1','XV','YV','XAve','YAve','YStd','YBoots','sinParams'};
    varTypes = {'double','cell','cell','cell','cell','cell','cell','cell','cell'};
    DirErrTargVelT = table('Size',[8,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);
    
    sbd = DataAll1(iSubj).sbd;
    t = tiledlayout('flow');

    iCondi = 0;
    
    % in CW, the direction error needs to flip to compare with CW
    for iDir = 1:2
        for iCond = CondIComp(iDir,:)
            nexttile
            iCondi = iCondi+1;
            % if iCond == 5
            %     set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            %     nexttile; % This creates the (2,1) tile
            % end
            datas1 = find([sbd.TarDir] == iCond & ([sbd.TrialStatus] == 1 | [sbd.TrialStatus] == 5));

            % plot the xline and yline
            hold on
            xline(deg2rad([0,90,180,270,360]),'k--','LineWidth', 1)
            yline(0,'k--','LineWidth', 1)

            % take the x and y
            XV = sbd.TarEnd2EAngWrap(datas1);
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
            aa = plot(XAve, YAve, 'k-.', 'LineWidth', 1.5);
            fill([XAve - YStd, fliplr(XAve + YStd)], [YAve - YStd, fliplr(YAve + YStd)],...
                colorRGB1(iCond,:), 'FaceAlpha', 0.3, 'EdgeColor', 'none');

            %%%%% plot the bootstrap moving average %%%%%
            ReTime = 1000;
            [YBootS, hl1] = F_CartPlot_BootS_CircMean(XV,YV,ReTime,winSize,stepSize,winRange);

            %%%%% plot the Fitting: sinwave fitting %%%%%
            YAve = YBootS.SampYAveAve; YAve1 = YAve(~isnan(YAve));
            XAve1 = XAve(~isnan(YAve));
            SineParams = sineFit(XAve1,YAve1,0);
            % plot the sinewave results
            Xfit = 0:stepSize:2*pi;
            Yfit = SineParams(1)+SineParams(2)*sin(2*pi*SineParams(3)*Xfit+SineParams(4));
            bb = plot(Xfit,Yfit,'k:', 'LineWidth', 1.5);

            %%%%% plot the Fitting: FT fit %%%%%
            % seems like the sineFit function claim that FFT is not good for less periods data

            SinPara = ['y=',num2str(SineParams(1),'%.2f'),'+',num2str(SineParams(2),'%.2f'),'sin(2pi*',num2str(SineParams(3),'%.2f'),'x','+',num2str(SineParams(4),'%.2f'),')'];
            legend([aa, hl1, bb],{'Moving Ave','Bootstrap',SinPara},'Box','on','AutoUpdate','off','FontSize',12,'Location','best')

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
            DirErrTargVelT.Condi(iCondi) = iCond;
            DirErrTargVelT.datas1(iCondi) = {datas1};
            DirErrTargVelT.XV(iCondi) = {XV};
            DirErrTargVelT.YV(iCondi) = {YV};
            DirErrTargVelT.XAve(iCondi) = {XAve};
            DirErrTargVelT.YAve(iCondi) = {YAve};
            DirErrTargVelT.YStd(iCondi) = {YStd};
            DirErrTargVelT.YBoots(iCondi) = {YBootS};
            DirErrTargVelT.sinParams(iCondi) = {SineParams};

        end
    end

    sgtitle(PartInfo.Names{iSubj})

    % save data for all conditions into each participants
    DataAll1(iSubj).sbd.DirErrTargVelT = DirErrTargVelT;

    % % save figure
    savefig(gcf,[ResultDir,'DirErr_Targ_Spd_Step9_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_Step9_',PartInfo.Names{iSubj},'.png'])
end

%% 2. The direction error, cross correlation, per velocity
for iSubj = 1:SubjSize
    % CCW and CW seperately 
    
    sbd = DataAll1(iSubj).sbd;
    iCondi = 0;
    for iDir = 1:2
        iFigAcc = iFigAcc +1;
        figure(iFigAcc)
        set(gcf,'Position',[1,154,1444,712]);
        iSubFig = 0;
        iCondi = iCondi+1; % for the stationary conditions

        % take the stationary condition
        XVsta = sbd.DirErrTargVelT.XV{iCondi};
        YVsta = sbd.DirErrTargVelT.YV{iCondi};
        XAvesta = sbd.DirErrTargVelT.XAve{iCondi};
        YAvesta = sbd.DirErrTargVelT.YAve{iCondi};
        YBootssta = sbd.DirErrTargVelT.YBoots{iCondi}.SampYAveAve;

        for iCond = CondIComp(iDir,2:end)
            iSubFig = iSubFig+1;
            iCondi = iCondi+1;
            % take the moving condition data
            XV = sbd.DirErrTargVelT.XV{iCondi};
            YV = sbd.DirErrTargVelT.YV{iCondi};
            XAve = sbd.DirErrTargVelT.XAve{iCondi};
            YAve = sbd.DirErrTargVelT.YAve{iCondi};
            YBoots = sbd.DirErrTargVelT.YBoots{iCondi}.SampYAveAve;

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

            ylim(ylimAngErrOri)
            yticks(deg2rad(-50:25:50))
            yticklabels(-50:25:50)

            title(LegText{iCond},'FontWeight','normal');
            if iCond == 2 || iCond == 5
                xlabel('Targ Direction at Sacc End, °')
                ylabel('Sacc Dir Error, °')
            end
            set(gca,'Fontsize',16)

            %%%%% xcorr normalized one %%%%%
            % have to remove the nan ones
            XAve(isnan(YBoots)) = [];
            YBootssta(isnan(YBoots)) = [];
            YBoots(isnan(YBoots)) = [];

            subplot(2,3,iSubFig+3);
            lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
            lagsX = [-fliplr(lagsX),0,lagsX];

            YBootsDeMean = YBoots - circ_mean(YBoots');
            YBootsstaDeMean = YBootssta - circ_mean(YBootssta');
            [r,~] = xcorr(YBootsDeMean,YBootsstaDeMean,'normalized');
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

            % save the data into sbd.DirErrTargVelT
            sbd.DirErrTargVelT.lagsX{iCondi} = lagsX;
            sbd.DirErrTargVelT.xcorrR{iCondi} = r;
            sbd.DirErrTargVelT.maxlagsX{iCondi} = lagsXmax;
            sbd.DirErrTargVelT.rmax{iCondi} = rmax;

        end
        sgtitle(PartInfo.Names{iSubj})
        
        % save this figure: phase shift from
        % savefig(gcf,[ResultDir,'DirErr_Targ_Vel_Xcorr_',CondICompName{iDir},'-',PartInfo.Names{iSubj},'.fig']);
        % savebigPNG(gcf, [ResultDir,'DirErr_Targ_Vel_Xcorr_',CondICompName{iDir},'-',PartInfo.Names{iSubj},'.png']);
    end
    % shifts from polar version
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);
    iCondi = 0;
    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = iCondi+1;
        % plot the shift view on the polar plot
        polarplot(0:stepSize:2*pi,8*ones(size(0:stepSize:2*pi)),'k:','LineWidth',1)
        hold on
        % plot the zeroshift represent stationary condition
        l1 = polarplot([pi/2,0,3*pi/2],[10,0,10],'Color',colorRGB(1,:),'LineStyle','-','LineWidth',2);
        l = [];  ii = 0; lagsXmax = []; rmax = [];
        for iCond = CondIComp(iDir,2:end)
            iCondi = iCondi+1; ii = ii+1;
            lagsXmax(ii) = sbd.DirErrTargVelT.maxlagsX{iCondi};
            rmax(ii) = sbd.DirErrTargVelT.rmax{iCondi};
            l{ii} = polarplot([lagsXmax(ii)+pi/2,0,lagsXmax(ii)+3*pi/2],[10,0,10],...
                'Color',colorRGB(iCond,:),'LineStyle','-','LineWidth',2);
        end
        title(CondICompName{iDir},'FontWeight','normal')
        text1 = ['lags=',num2str(rad2deg(lagsXmax(1)),'%.2f'),' r=',num2str(rmax(1),'%.2f')];
        text2 = ['lags=',num2str(rad2deg(lagsXmax(2)),'%.2f'),' r=',num2str(rmax(2),'%.2f')];
        text3 = ['lags=',num2str(rad2deg(lagsXmax(3)),'%.2f'),' r=',num2str(rmax(3),'%.2f')];
        legend([l{1},l{2},l{3}],{text1,text2,text3},'Box','off','AutoUpdate','off','FontSize',16,'Location','southoutside')
        rlim([0,12])
        set(gca,'FontSize',16)
        hold off
    end
    % save data for this condition
    DataAll1(iSubj).sbd.DirErrTargVelT = sbd.DirErrTargVelT;
    
    save this figure: phase shift from 
    savefig(gcf,[ResultDir,'DirErr_Targ_Vel_Xcorr_Phase_',PartInfo.Names{iSubj},'.fig']);
    savebigPNG(gcf, [ResultDir,'DirErr_Targ_Vel_Xcorr_Phase_',PartInfo.Names{iSubj},'.png'])

    sgtitle(PartInfo.Names{iSubj})
end

%% 3. Dir error, offset, amplitude, frequency, phase shift, per velocity
numRows = SubjSize; varNames = {'SinFit_Offset','SinFit_amp','SinFit_f','SinFit_PhiS','XCorr_PhiS'};
varTypes = {'cell','cell','cell','cell','cell'};
DirErrTargVelTAll = table('Size',[SubjSize,length(varNames)],'VariableTypes',varTypes,'VariableNames',varNames);

for iSubj = 1:SubjSize
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[49,62,992,810]);

    DirErrTargVelT = DataAll1(iSubj).sbd.DirErrTargVelT;

    % compare offset first
    subplot(2,2,1)
    SinFit_Offset = zeros(2,4); % first row CCW, second row CW
    iCondi = 0;
    for iDir = 1:2
        for iCond = 1:4
            iCondi = iCondi +1;
            SinFit_Offset(iDir,iCond) = DirErrTargVelT.sinParams{iCondi}(1);
        end
    end
    % plot the CCW
    hold on
    plot(1:4,SinFit_Offset(1,:),'k-','LineWidth',2)
    plot(1:4,SinFit_Offset(2,:),'k--','LineWidth',2)
    legend({'CCW','CW'},'Box','off','AutoUpdate','off','FontSize',15);
    % mark different speed
    scatter(1:4, SinFit_Offset(1,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
    scatter(1:4, SinFit_Offset(2,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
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
    SinFit_amp = zeros(2,4); % first row CCW, second row CW
    iCondi = 0;
    for iDir = 1:2
        for iCond = 1:4
            iCondi = iCondi +1;
            SinFit_amp(iDir,iCond) = DirErrTargVelT.sinParams{iCondi}(2);
        end
    end
    % plot the CCW
    hold on
    plot(1:4,SinFit_amp(1,:),'k-','LineWidth',2)
    plot(1:4,SinFit_amp(2,:),'k--','LineWidth',2)
    legend({'CCW','CW'},'Box','off','AutoUpdate','off','FontSize',15);
    % mark different speed
    scatter(1:4, SinFit_amp(1,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
    scatter(1:4, SinFit_amp(2,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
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
    SinFit_f = zeros(2,4); % first row CCW, second row CW
    iCondi = 0;
    for iDir = 1:2
        for iCond = 1:4
            iCondi = iCondi +1;
            SinFit_f(iDir,iCond) = DirErrTargVelT.sinParams{iCondi}(3);
        end
    end
    % plot the CCW
    hold on
    plot(1:4,SinFit_f(1,:),'k-','LineWidth',2)
    plot(1:4,SinFit_f(2,:),'k--','LineWidth',2)
    legend({'CCW','CW'},'Box','off','AutoUpdate','off','FontSize',15);
    % mark different speed
    scatter(1:4, SinFit_f(1,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
    scatter(1:4, SinFit_f(2,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
    hold off
    xticks(1:4)
    xticklabels(SpdName)
    xlabel('Speed')
    ylabel('Frequency')
    ylim([0,0.5])
    title('SinFit f')
    set(gca,'FontSize',16)
    axis square

    % compare Phase shift 
    subplot(2,2,4)
    SinFit_PhiS = zeros(2,4); % first row CCW, second row CW
    XCorr_PhiS = zeros(2,4);
    iCondi = 0;
    for iDir = 1:2
        for iCond = 1:4
            iCondi = iCondi +1;
            SinFit_PhiS(iDir,iCond) = DirErrTargVelT.sinParams{iCondi}(4);
        end
        SinFit_PhiS(iDir,:) = wrapToPi(SinFit_PhiS(iDir,:) - SinFit_PhiS(iDir,1));
    end
    XCorr_PhiS(1,:) = wrapToPi([0,[DirErrTargVelT.maxlagsX{2:4}]]);
    XCorr_PhiS(2,:) = wrapToPi([0,[DirErrTargVelT.maxlagsX{6:8}]]);
    % plot the CCW
    hold on
    l1 = plot(1:4,SinFit_PhiS(1,:),'k-','LineWidth',2);
    l2 = plot(1:4,SinFit_PhiS(2,:),'k--','LineWidth',2);
    plot(1:4,XCorr_PhiS(1,:),'k-','LineWidth',2)
    plot(1:4,XCorr_PhiS(2,:),'k--','LineWidth',2)
    % mark different speed
    s1 = scatter(1:4, SinFit_PhiS(1,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none');
    scatter(1:4, SinFit_PhiS(2,:),36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
    s2 = scatter(1:4, XCorr_PhiS(1,:),80, colorRGB(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2);
    scatter(1:4, XCorr_PhiS(2,:),80, colorRGB(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)
    hold off
    legend([l1,l2,s1,s2],{'CCW','CW','SinFit','XCorr'},'Box','off','AutoUpdate','off','FontSize',15,'NumColumns',2);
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
    DirErrTargVelTAll.SinFit_Offset{iSubj} = SinFit_Offset;
    DirErrTargVelTAll.SinFit_amp{iSubj} = SinFit_amp;
    DirErrTargVelTAll.SinFit_f{iSubj} = SinFit_f;
    DirErrTargVelTAll.SinFit_PhiS{iSubj} = SinFit_PhiS;
    DirErrTargVelTAll.XCorr_PhiS{iSubj} = XCorr_PhiS;

    % save this figure: phase shift from 
    % savefig(gcf,[ResultDir,'DirErr_Targ_Vel_Param_',PartInfo.Names{iSubj},'.fig']);
    % savebigPNG(gcf, [ResultDir,'DirErr_Targ_Vel_Param_',PartInfo.Names{iSubj},'.png']);

end
GroupData.DirErrTargVelTAll = DirErrTargVelTAll;

%% 4. Dir Error, all participants, sinFit
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);

t = tiledlayout('flow');
iCondi = 0;

XAve = DataAll1(1).sbd.DirErrTargVelT.XAve{1};
YBootsAllAve = zeros(height(DataAll1(1).sbd.DirErrTargVelT),length(XAve));
YBootsAllStd = zeros(height(DataAll1(1).sbd.DirErrTargVelT),length(XAve));
for iDir = 1:2
    for iCond = CondIComp(iDir,1:end)
        nexttile
        iCondi = iCondi+1;
        % insert the data
        YBootsAll = zeros(SubjSize,length(XAve));
        hold on

        for iSubj = 1:SubjSize
            DirErrTargVelT = DataAll1(iSubj).sbd.DirErrTargVelT;
            YBootsAll(iSubj,:) = DirErrTargVelT.YBoots{iCondi}.SampYAveAve;
            plot(XAve,YBootsAll(iSubj,:),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1)
        end
        YBootsAllAve(iCondi,:) = circ_mean_nan(YBootsAll);
        YBootsAllStd(iCondi,:) = circ_std_nan(YBootsAll);
        
        %%%%% plot the average dir error %%%%%
        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(XAve,YBootsAllAve(iCondi,:),YBootsAllStd(iCondi,:));
        set(hl1,'color','k','LineStyle','-','LineWidth',2.5);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        %%%%% fit the sinFit %%%%%
        SineParams = sineFit(XAve,YBootsAllAve(iCondi,:),0);
        % plot the sinewave results
        Xfit = 0:stepSize:2*pi;
        Yfit = SineParams(1)+SineParams(2)*sin(2*pi*SineParams(3)*Xfit+SineParams(4));
        hl2 = plot(Xfit,Yfit,'k--', 'LineWidth', 2.5);

        SinPara = ['y=',num2str(SineParams(1),'%.2f'),'+',num2str(SineParams(2),'%.2f'),'sin(2pi*',num2str(SineParams(3),'%.2f'),'x','+',num2str(SineParams(4),'%.2f'),')'];
        legend(hl2,SinPara,'Box','on','AutoUpdate','off','FontSize',12,'Location','best')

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

        GroupData.DirErrTarVel.SineParams{iCondi} = SineParams;
    end
end
GroupData.DirErrTarVel.XAve = XAve;
GroupData.DirErrTarVel.YBootsAllAve = YBootsAllAve;
GroupData.DirErrTarVel.YBootsAllStd = YBootsAllStd;

%% 5. Dir Err, All Participants, Xcorr
iCondi = 0;

XAve = GroupData.DirErrTarVel.XAve;
YBootsAllAve = GroupData.DirErrTarVel.YBootsAllAve;
YBootsAllStd = GroupData.DirErrTarVel.YBootsAllStd;

for iDir = 1:2
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);
    iSubFig = 0;
    iCondi = iCondi+1; % for the stationary conditions

    YBootsAllAveSta = YBootsAllAve(iCondi,:);
    YBootsAllStdSta = YBootsAllStd(iCondi,:);

    for iCond = CondIComp(iDir,2:end)
        iCondi = iCondi+1;
        iSubFig = iSubFig+1;

        %%%%% plot the average dir error %%%%%
        subplot(2,3,iSubFig)
        hold on
        % use boundedline to plot which can also skip the nan point
        % plot stationary condition
        [hl1,hp] = boundedline(XAve,YBootsAllAveSta,YBootsAllStdSta);
        set(hl1,'color',colorRGB2(1,:),'LineStyle','-','LineWidth',2);
        set(hp,'FaceColor',colorRGB2(1,:),'FaceAlpha',0.3,'EdgeColor','none')

        [hl2,hp] = boundedline(XAve,YBootsAllAve(iCondi,:),YBootsAllStd(iCondi,:));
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

        legend([hl1,hl2],{LegText{1},LegText{iCond}},'Box','Off','AutoUpdate','off','FontSize',15)

        title(LegText{iCond},'FontWeight','normal');
        if iCond == 2 || iCond == 5
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Dir Error, °')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        % have to remove the nan ones
        subplot(2,3,iSubFig+3);
        lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
        lagsX = [-fliplr(lagsX),0,lagsX];

        YBootsAllAveMov_DeMean = YBootsAllAve(iCondi,:) - circ_mean(YBootsAllAve(iCondi,:)');
        YBootsAllAveSta_DeMean = YBootsAllAveSta - circ_mean(YBootsAllAveSta');
        [r,~] = xcorr(YBootsAllAveMov_DeMean,YBootsAllAveSta_DeMean,'normalized');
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

        GroupData.DirErrTarVel.lagsX{iCondi} = lagsX;
        GroupData.DirErrTarVel.xcorrR{iCondi} = r;
        GroupData.DirErrTarVel.maxlagsX(iCondi) = lagsXmax;
        GroupData.DirErrTarVel.rmax(iCondi) = rmax;
    end
    % savefig(gcf,[ResultDir,'DirErr_Targ_Vel_Xcorr_All_',CondICompName{iDir},'.fig']);
    % savebigPNG(gcf, [ResultDir,'DirErr_Targ_Vel_Xcorr_All_',CondICompName{iDir},'.png']);
end


%% 5.1 what if I just interpolate the data and see?
iCondi = 0;

XAve = GroupData.DirErrTarVel.XAve;
YBootsAllAve = GroupData.DirErrTarVel.YBootsAllAve;
YBootsAllStd = GroupData.DirErrTarVel.YBootsAllStd;

% interpolate the data
XAve1 = interp1(XAve,0.5:1:40.5,'spline');
[XAve,I] = sort([XAve,XAve1]);

for iDir = 1:2
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);
    iSubFig = 0;
    iCondi = iCondi+1; % for the stationary conditions

    YBootsAllAveSta = YBootsAllAve(iCondi,:);
    YBootsAllStdSta = YBootsAllStd(iCondi,:);
    YBootsAllAveSta1 = interp1(YBootsAllAveSta,0.5:1:40.5,'spline');
    YBootsAllStdSta1 = interp1(YBootsAllStdSta,0.5:1:40.5,'spline');
    aa = [YBootsAllAveSta,YBootsAllAveSta1]; YBootsAllAveSta = aa(I);
    aa = [YBootsAllStdSta,YBootsAllStdSta1]; YBootsAllStdSta = aa(I);

    for iCond = CondIComp(iDir,2:end)
        iCondi = iCondi+1;
        iSubFig = iSubFig+1;

        % take the moving condition
        YBootsAllAveMov = YBootsAllAve(iCondi,:);
        YBootsAllStdMov = YBootsAllStd(iCondi,:);
        YBootsAllAveMov1 = interp1(YBootsAllAveMov,0.5:1:40.5,'spline');
        YBootsAllStdMov1 = interp1(YBootsAllStdMov,0.5:1:40.5,'spline');
        aa = [YBootsAllAveMov,YBootsAllAveMov1]; YBootsAllAveMov = aa(I);
        aa = [YBootsAllStdMov,YBootsAllStdMov1]; YBootsAllStdMov = aa(I);

        %%%%% plot the average dir error %%%%%
        subplot(2,3,iSubFig)
        hold on
        % use boundedline to plot which can also skip the nan point
        % plot stationary condition
        [hl1,hp] = boundedline(XAve,YBootsAllAveSta,YBootsAllStdSta);
        set(hl1,'color',colorRGB2(1,:),'LineStyle','-','LineWidth',2);
        set(hp,'FaceColor',colorRGB2(1,:),'FaceAlpha',0.3,'EdgeColor','none')

        [hl2,hp] = boundedline(XAve,YBootsAllAveMov,YBootsAllStdMov);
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

        legend([hl1,hl2],{LegText{1},LegText{iCond}},'Box','Off','AutoUpdate','off','FontSize',15)

        title(LegText{iCond},'FontWeight','normal');
        if iCond == 2 || iCond == 5
            xlabel('Targ Direction at Sacc End, °')
            ylabel('Sacc Dir Error, °')
        end
        set(gca,'Fontsize',16)

        %%%%% xcorr normalized one %%%%%
        % have to remove the nan ones
        subplot(2,3,iSubFig+3);
        lagsX = cumsum(XAve(2:end) - XAve(1:end-1));
        lagsX = [-fliplr(lagsX),0,lagsX];
        [r,~] = xcorr(YBootsAllAveMov,YBootsAllAveSta,'normalized');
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

        % GroupData.DirErrTarVel.lagsX{iCondi} = lagsX;
        % GroupData.DirErrTarVel.xcorrR{iCondi} = r;
        % GroupData.DirErrTarVel.maxlagsX(iCondi) = lagsXmax;
        % GroupData.DirErrTarVel.rmax(iCondi) = rmax;
    end
end
% savefig(gcf,[ResultDir,'DirErr_Targ_Spd_Xcorr_All','.fig']);
% savebigPNG(gcf, [ResultDir,'DirErr_Targ_Spd_Xcorr_All','.png']);

%% 6, plot the polar version, and show what the tilting looks like
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[31,228,1486,712]);

TV = mod(GroupData.DirErrTarVel.XAve + pi/2, 2*pi);
TV = [TV,TV(1)];

iCondi = 0;
for iDir = 1:2
    subplot(1,2,iDir)
    for iCond = CondIComp(iDir,1:end)
        iCondi = iCondi+1;
        % plot the result saved above
        RV = [GroupData.DirErrTarVel.YBootsAllAve(iCondi,:),GroupData.DirErrTarVel.YBootsAllAve(iCondi,1)];
        yoffset = GroupData.DirErrTarVel.SineParams{iCondi}(1);
        % RV = RV-yoffset;

        % plot the first fline
        polarplot(TV,RV,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
        hold on

        % plot the reference line
        lagsXmax = GroupData.DirErrTarVel.maxlagsX(iCondi);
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
end

%% 7. check the parameters for all subject and average across subjects

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,62,992,810]);

DirErrTargVelTAll = GroupData.DirErrTargVelTAll;
SineParaAve = cell2mat(GroupData.DirErrTarVel.SineParams');

% compare offset first
subplot(2,3,1)
SinFit_OffsetAll = cell2mat(DirErrTargVelTAll.SinFit_Offset); % first row CCW, second row CW
SinFit_OffsetAll_CCW = SinFit_OffsetAll(1:2:end-1,:);
SinFit_OffsetAll_CW = SinFit_OffsetAll(2:2:end,:);
SinFit_OffsetAll_CCW_Ave = circ_mean(SinFit_OffsetAll_CCW);
SinFit_OffsetAll_CW_Ave = circ_mean(SinFit_OffsetAll_CW);

hold on
% plot the CCW and CW for all participants
plot(repmat(1:4,SubjSize,1)',SinFit_OffsetAll_CCW','-','LineWidth',0.5,'Color',[0.3 0.3 0.3])
plot(repmat(1:4,SubjSize,1)',SinFit_OffsetAll_CW','--','LineWidth',0.5,'Color',[0.3 0.3 0.3])
% plot the CCW and CW for the averag cross speed
l1 = plot(1:4,SinFit_OffsetAll_CCW_Ave,'r-','LineWidth',2);
l2 = plot(1:4,SinFit_OffsetAll_CW_Ave,'r--','LineWidth',2);
% mark different speed
scatter(1:4, SinFit_OffsetAll_CCW_Ave,36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
scatter(1:4, SinFit_OffsetAll_CW_Ave,36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')

% plot the average direction error offset
SinFit_OffsetAve_CCW = SineParaAve(1:4,1)';
SinFit_OffsetAve_CW = SineParaAve(5:8,1)';
% plot the CCW and CW for the averag cross speed
l3 = plot(1:4,SinFit_OffsetAve_CCW,'k-','LineWidth',2);
l4 = plot(1:4,SinFit_OffsetAve_CW,'k--','LineWidth',2);
% mark different speed
scatter(1:4, SinFit_OffsetAve_CCW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)
scatter(1:4, SinFit_OffsetAve_CW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)

hold off
legend([l1,l2,l3,l4],{'CCW Indi Ave','CW Indi Ave','Ave','Ave'},'Box','off','AutoUpdate','off','FontSize',15,'NumColumns',2);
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
subplot(2,3,2)
SinFit_AmpAll = cell2mat(DirErrTargVelTAll.SinFit_amp); % first row CCW, second row CW
SinFit_AmpAll_CCW = SinFit_AmpAll(1:2:end-1,:);
SinFit_AmpAll_CW = SinFit_AmpAll(2:2:end,:);
SinFit_AmpAll_CCW_Ave = mean(SinFit_AmpAll_CCW);
SinFit_AmpAll_CW_Ave = mean(SinFit_AmpAll_CW);

hold on
% plot the CCW and CW for all participants
plot(repmat(1:4,SubjSize,1)',SinFit_AmpAll_CCW','-','LineWidth',0.5,'Color',[0.3 0.3 0.3])
plot(repmat(1:4,SubjSize,1)',SinFit_AmpAll_CW','--','LineWidth',0.5,'Color',[0.3 0.3 0.3])
% plot the CCW and CW for the averag cross speed
l1 = plot(1:4,SinFit_AmpAll_CCW_Ave,'r-','LineWidth',2);
l2 = plot(1:4,SinFit_AmpAll_CW_Ave,'r--','LineWidth',2);
% mark different speed
scatter(1:4, SinFit_AmpAll_CCW_Ave,36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
scatter(1:4, SinFit_AmpAll_CW_Ave,36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')

% plot the average direction error offset
SinFit_AmpAve_CCW = SineParaAve(1:4,2)';
SinFit_AmpAve_CW = SineParaAve(5:8,2)';
% plot the CCW and CW for the averag cross speed
l3 = plot(1:4,SinFit_AmpAve_CCW,'k-','LineWidth',2);
l4 = plot(1:4,SinFit_AmpAve_CW,'k--','LineWidth',2);
% mark different speed
scatter(1:4, SinFit_AmpAve_CCW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)
scatter(1:4, SinFit_AmpAve_CW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)

hold off
legend([l1,l2,l3,l4],{'CCW Indi Ave','CW Indi Ave','Ave','Ave'},'Box','off','AutoUpdate','off','FontSize',15,'NumColumns',2);
xticks(1:4)
xticklabels(SpdName)
xlabel('Speed')
ylabel('Amplitdue')
ylim([0,0.5])
title('SinFit Amp')
set(gca,'FontSize',16)
axis square

% compare frequency
subplot(2,3,4)

SinFit_fAll = cell2mat(DirErrTargVelTAll.SinFit_f); % first row CCW, second row CW
SinFit_fAll_CCW = SinFit_fAll(1:2:end-1,:);
SinFit_fAll_CW = SinFit_fAll(2:2:end,:);
SinFit_fAll_CCW_Ave = mean(SinFit_fAll_CCW);
SinFit_fAll_CW_Ave = mean(SinFit_fAll_CW);

hold on
% plot the CCW and CW for all participants
plot(repmat(1:4,SubjSize,1)',SinFit_fAll_CCW','-','LineWidth',0.5,'Color',[0.3 0.3 0.3])
plot(repmat(1:4,SubjSize,1)',SinFit_fAll_CW','--','LineWidth',0.5,'Color',[0.3 0.3 0.3])
% plot the CCW and CW for the averag cross speed
l1 = plot(1:4,SinFit_fAll_CCW_Ave,'r-','LineWidth',2);
l2 = plot(1:4,SinFit_fAll_CW_Ave,'r--','LineWidth',2);
% mark different speed
scatter(1:4, SinFit_fAll_CCW_Ave,36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
scatter(1:4, SinFit_fAll_CW_Ave,36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')

% plot the average direction error offset
SinFit_fAve_CCW = SineParaAve(1:4,3)';
SinFit_fAve_CW = SineParaAve(5:8,3)';
% plot the CCW and CW for the averag cross speed
l3 = plot(1:4,SinFit_fAve_CCW,'k-','LineWidth',2);
l4 = plot(1:4,SinFit_fAve_CW,'k--','LineWidth',2);
% mark different speed
scatter(1:4, SinFit_fAve_CCW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)
scatter(1:4, SinFit_fAve_CW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)
hold off

legend([l1,l2,l3,l4],{'CCW Indi Ave','CW Indi Ave','Ave','Ave'},'Box','off','AutoUpdate','off','FontSize',15,'NumColumns',2);
xticks(1:4)
xticklabels(SpdName)
xlabel('Speed')
ylabel('Frequency')
ylim([0,0.5])
title('SinFit f')
set(gca,'FontSize',16)
axis square

% compare Phase shift from sine fit
subplot(2,3,5)

SinFit_PhiSAll = cell2mat(DirErrTargVelTAll.SinFit_PhiS); % first row CCW, second row CW
SinFit_PhiSAll_CCW = SinFit_PhiSAll(1:2:end-1,:); 
SinFit_PhiSAll_CW = SinFit_PhiSAll(2:2:end,:);
SinFit_PhiSAll_CCW_Ave = circ_mean(SinFit_PhiSAll_CCW);
SinFit_PhiSAll_CW_Ave = circ_mean(SinFit_PhiSAll_CW);

hold on
% plot the CCW and CW for all participants
plot(repmat(1:4,SubjSize,1)',SinFit_PhiSAll_CCW','-','LineWidth',0.5,'Color',[0.3 0.3 0.3])
plot(repmat(1:4,SubjSize,1)',SinFit_PhiSAll_CW','--','LineWidth',0.5,'Color',[0.3 0.3 0.3])
% plot the CCW and CW for the averag cross speed
l1 = plot(1:4,SinFit_PhiSAll_CCW_Ave,'r-','LineWidth',2);
l2 = plot(1:4,SinFit_PhiSAll_CW_Ave,'r--','LineWidth',2);
% mark different speed
scatter(1:4, SinFit_PhiSAll_CCW_Ave,36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
scatter(1:4, SinFit_PhiSAll_CW_Ave, 36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')

% plot the average direction error offset
SinFit_PhiSAve_CCW = SineParaAve(1:4,4)'; SinFit_PhiSAve_CCW = wrapToPi(SinFit_PhiSAve_CCW - SinFit_PhiSAve_CCW(1));
SinFit_PhiSAve_CW = SineParaAve(5:8,4)'; SinFit_PhiSAve_CW = wrapToPi(SinFit_PhiSAve_CW - SinFit_PhiSAve_CW(1));
% plot the CCW and CW for the averag cross speed
l3 = plot(1:4,SinFit_PhiSAve_CCW,'k-','LineWidth',2);
l4 = plot(1:4,SinFit_PhiSAve_CW,'k--','LineWidth',2);
% mark different speed
scatter(1:4, SinFit_PhiSAve_CCW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)
scatter(1:4, SinFit_PhiSAve_CW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)

hold off
legend([l1,l2,l3,l4],{'CCW Indi Ave','CW Indi Ave','Ave','Ave'},'Box','off','AutoUpdate','off','FontSize',15,'NumColumns',2);

xticks(1:4)
xticklabels(SpdName)
xlabel('Speed')
ylabel('Phase Shift, °')
ylim(deg2rad([-180,180]))
yticks(deg2rad(-180:60:180))
yticklabels(-180:60:180)
title('Phase Shift SinFit')
set(gca,'FontSize',16)
axis square

% compare Phase shift from XCorr
subplot(2,3,6)

XCorr_PhiSAll = cell2mat(DirErrTargVelTAll.XCorr_PhiS); % first row CCW, second row CW
XCorr_PhiSAll_CCW = XCorr_PhiSAll(1:2:end-1,:); 
XCorr_PhiSAll_CW = XCorr_PhiSAll(2:2:end,:);
XCorr_PhiSAll_CCW_Ave = circ_mean(XCorr_PhiSAll_CCW);
XCorr_PhiSAll_CW_Ave = circ_mean(XCorr_PhiSAll_CW);

hold on
% plot the CCW and CW for all participants
plot(repmat(1:4,SubjSize,1)',XCorr_PhiSAll_CCW','-','LineWidth',0.5,'Color',[0.3 0.3 0.3])
plot(repmat(1:4,SubjSize,1)',XCorr_PhiSAll_CW','--','LineWidth',0.5,'Color',[0.3 0.3 0.3])
% plot the CCW and CW for the averag cross speed
l1 = plot(1:4,XCorr_PhiSAll_CCW_Ave,'r-','LineWidth',2);
l2 = plot(1:4,XCorr_PhiSAll_CW_Ave,'r--','LineWidth',2);
% mark different speed
scatter(1:4, XCorr_PhiSAll_CCW_Ave,36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')
scatter(1:4, XCorr_PhiSAll_CW_Ave, 36, colorRGB(1:4,:),'MarkerFaceColor','flat','MarkerEdgeColor','none')

% plot the average direction error offset
XCorr_PhiSAve_CCW = GroupData.DirErrTarVel.maxlagsX(1:4); 
XCorr_PhiSAve_CW = GroupData.DirErrTarVel.maxlagsX(5:8); 
% plot the CCW and CW for the averag cross speed
l3 = plot(1:4,XCorr_PhiSAve_CCW,'k-','LineWidth',2);
l4 = plot(1:4,XCorr_PhiSAve_CW,'k--','LineWidth',2);
% mark different speed
scatter(1:4, XCorr_PhiSAve_CCW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)
scatter(1:4, XCorr_PhiSAve_CW,80, colorRGB2(1:4,:),'MarkerEdgeColor','flat','Marker','x','LineWidth',2)

hold off
legend([l1,l2,l3,l4],{'CCW Indi Ave','CW Indi Ave','Ave','Ave'},'Box','off','AutoUpdate','off','FontSize',15,'NumColumns',2);

xticks(1:4)
xticklabels(SpdName)
xlabel('Speed')
ylabel('Phase Shift, °')
ylim(deg2rad([-180,180]))
yticks(deg2rad(-180:60:180))
yticklabels(-180:60:180)
title('Phase Shift')
set(gca,'FontSize',16)
axis square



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

        %%%%% plot the average dir error %%%%%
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
        % yoffset = GroupData.DirErrTarVel.SineParams{iCondi}(1);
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