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
% Adjusted on Oct 27, 2026
%   I'm going to
% Adjusted on Nov 05, 2026
%   Instead of avg across bootstrap and fit on the avg, find a way to
%   summarize the fitting
%   use KDE to do all the tests - min to max, dc offset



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

colorRGB_cp = [0.9290 0.6940 0.1250;... %yellow
    0.4660 0.6740 0.1880;... % green;
    0.8500 0.3250 0.0980;... % red
    0.9290 0.6940 0.1250;... %yellow
    0.8500 0.3250 0.0980;... % red;
    0.4660 0.6740 0.1880]; % green
colorRGB_cp1 = [248, 222, 126;... % yellow 246, 219, 117
    206, 232, 195;... % green
    246, 210, 168;... % red
    248, 222, 126;... % yellow
    246, 210, 168;... % red
    206, 232, 195]/255; % green
colorRGB_cp2 = [206, 137, 56;... % yellow 238, 169, 60 194, 123, 55
    85, 161, 92;... % green,2)
    213, 95, 43;... % red
    206, 137, 56;... % yellow
    213, 95, 43;... % red
    85, 161, 92]/255; % green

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
ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Nov05_26_Fit_Summary_New_OnlyDirErr/';

%% 3. Seperating the phi results by KDE, Dir error
% only rotations may show bimodality so I want to focus on how to treat this
% use KDE -> findpeaks to find peak, I will do this anyway!
% iSubj = 1;
% iComp = 1;
% df the kde para
stepsz = 2; pts = -180:stepsz:180; theta = deg2rad(pts);fSigma = 0.15;
% color list
% colorlist
phiKDEAll = cell(1,length(CGrp)); phiSfKDEAll = cell(1,length(CGrp));
for iSubj = 1:SubjSize
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,1444,712]);
    for iComp = 1:length(CGrp)
        subplot(2,3,iComp)
        % take the data
        phi1 = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAll{iSubj}{iComp}(1,:);
        phiSf1 = GroupData.DirErrTargSpdTAvg_40_2.fitPSfAllAll{iSubj}{iComp}(1,:);
        % do KDE
        phi1KDE = circ_ksdensity(phi1,theta,[-pi,pi],fSigma);
        phiSf1KDE = circ_ksdensity(phiSf1,theta,[-pi,pi],fSigma);

        % plot the results
        hold on
        % hist first
        histogram(phiSf1,'BinWidth',pi/30,'FaceColor',[0.6 0.6 0.6],'FaceAlpha',0.6,'EdgeColor','none')
        histogram(phi1,'BinWidth',BWdf(iPara),'FaceColor',colorRGB(CGrp(iComp,1),:),'FaceAlpha',0.6,'EdgeColor','none')
        % overlay the kde on the histgram
        plot(theta,phi1KDE*100,'k-','LineWidth',1);
        plot(theta,phiSf1KDE*100,'k:');

        xlim([-pi,pi]);
        xticks(-pi:pi/2:pi);
        xticklabels(rad2deg(-pi:pi/2:pi))
        ylim([0,500]);
        title(CGrpTitle{iComp});
        if iComp == 1
            ylabel('Counts')
            xlabel(xlb{1})
        end
        set(gca,'Fontsize',16)
        hold off
        phiKDEAll{iComp}(iSubj,:) = phi1KDE;
        phiSfKDEAll{iComp}(iSubj,:) = phiSf1KDE;
    end

    sgtitle([PartInfo.Names{iSubj},', ',xlb{1}])
    savefig(gcf,[ResultDir,'DirErr_CompWithFit_cshift_',PartInfo.Names{iSubj},'_phiKDE','.fig']);
    savebigPNG(gcf, [ResultDir,'DirErr_CompWithFit_cshift_',PartInfo.Names{iSubj},'_phiKDE','.png'])
    close all
end

GroupData.DirErrTargSpdTAvg_40_2.phiKDE_theta = theta;
GroupData.DirErrTargSpdTAvg_40_2.phiKDE_fSigma = fSigma;
GroupData.DirErrTargSpdTAvg_40_2.phiKDEAll = phiKDEAll;
GroupData.DirErrTargSpdTAvg_40_2.phiSfKDEAll = phiSfKDEAll;

%% 4. summarize the KDE of rotation and permutation test, dir error
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);

theta = GroupData.DirErrTargSpdTAvg_40_2.phiKDE_theta;
fSigma = GroupData.DirErrTargSpdTAvg_40_2.phiKDE_fSigma;
phiKDEAll = GroupData.DirErrTargSpdTAvg_40_2.phiKDEAll;
phiSfKDEAll = GroupData.DirErrTargSpdTAvg_40_2.phiSfKDEAll;

for iComp = 1:6
    subplot(2,3,iComp)
    hold on
    % take the subject observations and shuffle
    phiKDE = phiKDEAll{iComp};
    phiSfKDE = phiSfKDEAll{iComp};

    plot((theta.*ones(SubjSize,1))',phiKDE',"Color",colorRGB_cp1(iComp,:),'LineStyle','-','LineWidth',1)
    plot((theta.*ones(SubjSize,1))',phiSfKDE',"Color",colorRGB_cp1(iComp,:),'LineStyle','--','LineWidth',1)

    % get the mean and std
    phiKDEAvg = mean(phiKDE,'omitnan');
    phiKDEStd = std(phiKDE,'omitnan');
    phiKDE_lo = prctile(phiKDE,16,1);
    phiKDE_hi = prctile(phiKDE,84,1);
    phiSfKDEAvg = mean(phiSfKDE,'omitnan');
    phiSfKDEStd = std(phiSfKDE,'omitnan');
    phiSfKDE_lo = prctile(phiSfKDE,16,1);
    phiSfKDE_hi = prctile(phiSfKDE,84,1);

    % plot(theta,phiKDEAvg,'color','k','LineStyle','-','LineWidth',2);
    % plot(theta,phiSfKDEAvg,'color','k','LineStyle','--','LineWidth',2);


    [hl1,hp] = boundedline(theta,phiKDEAvg,[phiKDEAvg - phiKDE_lo; phiKDE_hi - phiKDEAvg]');
    % [hl1,hp] = boundedline(theta,phiKDEAvg,[zeros(size(phiKDEStd)) ; phiKDEStd]');
    set(hl1,'color','k','LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB_cp2(iComp,:),'FaceAlpha',0.3,'EdgeColor','none')
    [hl1,hp] = boundedline(theta,phiSfKDEAvg,[phiSfKDEAvg - phiSfKDE_lo; phiSfKDE_hi - phiSfKDEAvg]');
    % [hl1,hp] = boundedline(theta,phiSfKDEAvg,[zeros(size(phiSfKDEStd)); phiSfKDEStd]');
    set(hl1,'color','k','LineStyle','--','LineWidth',2);
    set(hp,'FaceColor',[0.5 0.5 0.5],'FaceAlpha',0.3,'EdgeColor','none')

    % win = theta<=pi/4 & theta >=-pi/4;
    % % do the permutation
    % [clusters, p_values, ~, ~ ] = permutest(phiKDE(:,win)', phiSfKDE(:,win)','true', 0.05, 1000);
    % F_CartPlotSigBar_Cluster(clusters, theta(win), p_values, 0.05, 2.8);

    xline(-pi:pi/2:pi,'k:')

    hold off
    xlim([-pi,pi]);
    xticks(-pi:pi/2:pi);
    xticklabels(rad2deg(-pi:pi/2:pi))
    ylim([-1,3])
    if iComp == 1
        ylabel('KDE')
        xlabel(xlb{1})
    end
    set(gca,'Fontsize',16)

    % GroupData.DirErrTargSpdTAvg_40_2.phiKDE_clusters{iComp} = clusters;
    % GroupData.DirErrTargSpdTAvg_40_2.phiKDE_p_values{iComp} = p_values;
end
savefig(gcf,[ResultDir,'DirErr_CompWithFit_cshift_phiKDE_All_ErrorBothSide','.fig']);
savebigPNG(gcf, [ResultDir,'DirErr_CompWithFit_cshift_phiKDE_All_ErrorBothSide','.png'])
% GroupData.DirErrTargSpdTAvg_40_2.phiKDE_win = win;

%% 5. summarize the KDE of rotation and permutation test, dir error
iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,1,482,893]);
pLoc = [2.7 2.8 2.9 2.7 2.8 2.9];
win = GroupData.DirErrTargSpdTAvg_40_2.phiKDE_win;
for iComp = 1:6
    if iComp <=3
        subplot(2,1,1)
        title(CGrpTitle{1});
    else
        subplot(2,1,2)
        title(CGrpTitle{2});
    end
    hold on
    % take the subject observations and shuffle
    phiKDE = phiKDEAll{iComp};
    phiSfKDE = phiSfKDEAll{iComp};

    % get the mean and std
    phiKDEAvg = mean(phiKDE,'omitnan');
    phiKDEStd = std(phiKDE,'omitnan');
    phiKDE_lo = prctile(phiKDE,16,1);
    phiKDE_hi = prctile(phiKDE,84,1);
    phiSfKDEAvg = mean(phiSfKDE,'omitnan');
    phiSfKDEStd = std(phiSfKDE,'omitnan');
    phiSfKDE_lo = prctile(phiSfKDE,16,1);
    phiSfKDE_hi = prctile(phiSfKDE,84,1);

    % plot(theta,phiKDEAvg,'color',colorRGB_cp2(iComp,:),'LineStyle','-','LineWidth',2);
    % plot(theta,phiSfKDEAvg,'color',colorRGB_cp1(iComp,:),'LineStyle','--','LineWidth',1);
    % [hl1,hp] = boundedline(theta,phiKDEAvg,[phiKDEAvg - phiKDE_lo; phiKDE_hi - phiKDEAvg]');
    [hl1,hp] = boundedline(theta,phiKDEAvg,[zeros(size(phiKDEStd)) ; phiKDEStd]');
    set(hl1,'color',colorRGB_cp2(iComp,:),'LineStyle','-','LineWidth',2);
    set(hp,'FaceColor',colorRGB_cp2(iComp,:),'FaceAlpha',0.2,'EdgeColor','none')
    % [hl1,hp] = boundedline(theta,phiSfKDEAvg,[phiSfKDEAvg - phiSfKDE_lo; phiSfKDE_hi - phiSfKDEAvg]');
    [hl1,hp] = boundedline(theta,phiSfKDEAvg,[zeros(size(phiSfKDEStd)); phiSfKDEStd]');
    set(hl1,'color',colorRGB_cp1(iComp,:),'LineStyle','--','LineWidth',2);
    set(hp,'FaceColor',[0.5 0.5 0.5],'FaceAlpha',0.3,'EdgeColor','none')

    clusters = GroupData.DirErrTargSpdTAvg_40_2.phiKDE_clusters{iComp};
    p_values = GroupData.DirErrTargSpdTAvg_40_2.phiKDE_p_values{iComp};

    F_CartPlotSigBar_Cluster(clusters, theta(win), p_values, 0.05, pLoc(iComp));
    if iComp == 1
        ylabel('KDE')
        xlabel(xlb{1})
    end
end

subplot(2,1,1)
xlim([-pi/2,pi/2]);
xticks(-pi/2:pi/4:pi/2);
xticklabels(rad2deg(-pi/2:pi/4:pi/2))
ylim([0,3])
xline(0,'k:')
set(gca,'Fontsize',16)

subplot(2,1,2)
xlim([-pi/2,pi/2]);
xticks(-pi/2:pi/4:pi/2);
xticklabels(rad2deg(-pi/2:pi/4:pi/2))
ylim([0,3])
xline(0,'k:')
set(gca,'Fontsize',16)

savefig(gcf,[ResultDir,'DirErr_CompWithFit_cshift_phiKDE_All_90Section_1SideStd','.fig']);
savebigPNG(gcf, [ResultDir,'DirErr_CompWithFit_cshift_phiKDE_All_90Section_1SideStd','.png'])


%% 6. Summarize the median results for dc offset, amp, and r2
MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};

ylimdf = {deg2rad([-20,30]),[0,6],nan,[0,1]};
ytkdf = {deg2rad(-20:10:30),0:2:6,nan,0:0.2:1};
ytklbdf = {-20:10:30,0:2:6,nan,0:0.2:1};

for iPara = [2,3,5]
    iFigAcc = iFigAcc +1;
    figure(iFigAcc)
    set(gcf,'Position',[49,1,482,893]);

    for iComp = 1:length(CGrp)
        if iComp <=3
            subplot(2,1,1)
            title(CGrpTitle{1});
        else
            subplot(2,1,2)
            title(CGrpTitle{2});
        end

        hold on
        for iSubj = 1:SubjSize
            % plot the observation first
            para = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAll{iSubj}{iComp}(iPara,:);
            para(isnan(para)) = [];
            para_md = median(para);
            para_25_75 = quantile(para,[0.25,0.75]);
            errorbar(iComp+0.2,para_md,para_25_75(1)-para_md,para_md-para_25_75(2),MarkType{iSubj},...
                'MarkerSize',5,'LineWidth',0.8,'Color',colorRGB_cp2(iComp,:));

            % then plot the shuffle
            para = GroupData.DirErrTargSpdTAvg_40_2.fitPSfAllAll{iSubj}{iComp}(iPara,:);
            para(isnan(para)) = [];
            para_md = median(para);
            para_25_75 = quantile(para,[0.25,0.75]);
            errorbar(iComp-0.2,para_md,para_25_75(1)-para_md,para_md-para_25_75(2),MarkType{iSubj},...
                'MarkerSize',5,'LineWidth',0.8,'Color',[0.8 0.8 0.8],'LineStyle','--');

        end

        hold off
        if iComp == 1
            ylabel(xlb{iPara})
            xlabel('Compare Group')
        end
    end

    subplot(2,1,1)
    xlim([0.5,3.5])
    xticks([1,2,3])
    xticklabels({'Sta to 15','Sta to 30','Sta to 45'})
    ylim(ylimdf{iPara-1})
    yticks(ytkdf{iPara-1})
    yticklabels(ytklbdf{iPara-1})
    set(gca,'Fontsize',16)

    subplot(2,1,2)
    xlim([3.5,6.5])
    xticks([4,5,6])
    xticklabels({'15 to 30','45 to 15','30 to 45'})
    ylim(ylimdf{iPara-1})
    yticks(ytkdf{iPara-1})
    yticklabels(ytklbdf{iPara-1})
    set(gca,'Fontsize',16)
end



%% Do the Same analysis as above but for KDE
% havent finish the ppl ana
PPF_AllDataAna_FitCirTra_KDE

%% Do the Same analysis as above for amp error

PPF_AllDataAna_FitCirTra_AmpErr


%% Do the Same analysis as above for curvature


