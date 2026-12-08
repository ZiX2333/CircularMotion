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
% Adjusted on Nov 12, 2026
%   Analysis the rotation only significant part
%   Add single subject plots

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
malpha = 0.1;
alphalist = [1E-3,1E-2,0.05,0.1,1];
stars={'***','**','*','+',''}; 

% define the sign of significance


% [c,lags] = xcorr(AmpErrAveY(I), AmpErrAveY(I), 'normalized');
%         stem(lagsX,c,'color',colorRGB(iCond,:))

% result direction:
% ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Aug17_26_AmpError_Phase_Fit/';
ResultDir = '/Users/zixuan/Desktop/Pitt_Research/Interception Saccade/Experiment/Human/Circular/AllSubject2/ResultFig/Nov05_26_Fit_Summary_New/';

%% 1. plot the median results as the p value plots -> change to mean
CGrp = [2 1; 3 1; 4 1; 3 2; 4 2; 4 3]; % comp grp
CGrpTitle = {'15 to Sta','30 to Sta','45 to Sta','30 to 15','45 to 15','45 to 30'};

% marktyp = {'o','+','diamond','o','diamond','+'};
% CGrpTitleAll = {'Sta to Mov','Mov to Mov'};
% CpAdj = [-0.1,0,0.1,-0.1,0,0.1];

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[1,154,1444,712]);
% iSubj = 1;
% iComp = 1;

for iComp = 1:length(CGrp)
    subplot(2,3,iComp)
    hold on
    for iSubj = 1:13
        phi1 = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAll{iSubj}{iComp}(1,:);
        group = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAllGrpIdx{iSubj}{iComp};

        for iGrp = unique(group)
            phi1Grp = phi1(group == iGrp);
            phi1Grp(isnan(phi1Grp)) = [];
            phi1Grp_avg = wrapToPi(circ_mean(phi1Grp'));
            phi1Grp_std = wrapToPi(circ_std(phi1Grp'));
            % plot the quantile first
            plot([phi1Grp_avg - phi1Grp_std, phi1Grp_avg + phi1Grp_std],[iSubj,iSubj],'-', 'LineWidth', 5, 'Color', [0.8 0.8 0.8,0.5])
            % scatter the median
            % scatter(phi1Grp_md,iSubj,30,'k','marker',marktyp{iComp},'LineWidth',1)
            if phi1Grp_avg>-pi/4 && phi1Grp_avg <pi/2
                scatter(phi1Grp_avg,iSubj,40,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)
            else
                scatter(phi1Grp_avg,iSubj,40,colorRGB_cp1(iComp,:),'marker','|','LineWidth',2)
            end
        end

    end

    hold off
    xlim([-pi,pi]);
    xticks(-pi:pi/2:pi);
    xticklabels(rad2deg(-pi:pi/2:pi))
    ylim([0.5,13.5])
    yticks(1:13)
    yticklabels({'1','2','3','4','5','6','7','8','9','10','11','12','13'})
    xline(-pi:pi/2:pi,':')
    if iComp == 1
        ylabel('Subject')
        xlabel(xlb{1})
    end
    title(CGrpTitle{iComp});
    set(gca,'Fontsize',16)
end
savefig(gcf,[ResultDir,'DirErr_CompWithFit_cshift_PhiLocSummary_Seperate_Avg','.fig']);
savebigPNG(gcf, [ResultDir,'DirErr_CompWithFit_cshift_PhiLocSummary_Seperate_Avg','.png']);

%% 2. plot the median results as the p value plots, together, for rotations, dir error
marktyp = {'o','+','diamond','o','diamond','+'};
CGrpTitleAll = {'Sta to Mov','Mov to Mov'};
CpAdj = [-0.2,0,0.2,-0.2,0,0.2];

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,1,482,893]);
% iSubj = 1;
% iComp = 1;
phi1Grp_Avg_All = cell(1,13);
phi1Grp_Std_All = cell(1,13);

for iComp = 1:length(CGrp)
    if iComp <=3
        subplot(2,1,1)
        title(CGrpTitleAll{1});
    else
        subplot(2,1,2)
        title(CGrpTitleAll{2});
    end
    hold on
    for iSubj = 1:13
        phi1 = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAll{iSubj}{iComp}(1,:);
        group = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAllGrpIdx{iSubj}{iComp};
        for iGrp = unique(group)
            phi1Grp = phi1(group == iGrp);
            phi1Grp(isnan(phi1Grp)) = [];
            phi1Grp_avg = wrapToPi(circ_mean(phi1Grp'));
            phi1Grp_std = wrapToPi(circ_std(phi1Grp'));
            % plot the quantile first
            plot([phi1Grp_avg - phi1Grp_std, phi1Grp_avg + phi1Grp_std],[iSubj,iSubj]+CpAdj(iComp),'-', 'LineWidth', 1, 'Color', [0.8 0.8 0.8,0.5])
            % scatter the median
            % scatter(phi1Grp_md,iSubj,30,'k','marker',marktyp{iComp},'LineWidth',1)
            if phi1Grp_avg>-pi/4 && phi1Grp_avg <pi/2
                scatter(phi1Grp_avg,iSubj+CpAdj(iComp),15,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)
            else
                scatter(phi1Grp_avg,iSubj+CpAdj(iComp),15,colorRGB_cp1(iComp,:),'marker','|','LineWidth',2)
            end
            % save the data
            phi1Grp_Avg_All{iSubj}{iComp}(iGrp) = phi1Grp_avg;
            phi1Grp_Std_All{iSubj}{iComp}(iGrp) = phi1Grp_std;
        end
    end

    hold off
    xlim([-pi,pi]);
    xticks(-pi:pi/2:pi);
    xticklabels(rad2deg(-pi:pi/2:pi))
    ylim([0.5,13.5])
    yticks(1:13)
    yticklabels({'1','2','3','4','5','6','7','8','9','10','11','12','13'})
    xline(-pi:pi/2:pi,':')
    if iComp == 1
        ylabel('Subject')
        xlabel(xlb{1})
    end
    set(gca,'Fontsize',16)
end
% savefig(gcf,[ResultDir,'DirErr_CompWithFit_cshift_PhiLocSummary_Avg_1','.fig']);
% savebigPNG(gcf, [ResultDir,'DirErr_CompWithFit_cshift_PhiLocSummary_Avg_1','.png']);
% GroupData.DirErrTargSpdTAvg_40_2.phi1Grp_Avg_All = phi1Grp_Avg_All;
% GroupData.DirErrTargSpdTAvg_40_2.phi1Grp_Std_All = phi1Grp_Std_All;

%% 
CpAdj = [-0.2,0,0.2,-0.2,0,0.2];
CpAdjPPL = [-0.3,0,0.3,-0.3,0,0.3];

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,1,482,893]);
% iSubj = 1;
% iComp = 1;
phi1Grp_Avg_All = GroupData.DirErrTargSpdTAvg_40_2.phi1Grp_Avg_All;
phi1Grp_Std_All = GroupData.DirErrTargSpdTAvg_40_2.phi1Grp_Std_All;

for iComp = 1:length(CGrp)
    if iComp <=3
        subplot(2,1,1)
        title(CGrpTitleAll{1});
    else
        subplot(2,1,2)
        title(CGrpTitleAll{2});
    end
    hold on
    for iSubj = 1:13
        group = 1:length(phi1Grp_Avg_All{iSubj}{iComp});
        for iGrp = group
            phi1Grp_avg = phi1Grp_Avg_All{iSubj}{iComp}(iGrp);
            phi1Grp_std = phi1Grp_Std_All{iSubj}{iComp}(iGrp);
            % plot the std first
            plot([phi1Grp_avg - phi1Grp_std, phi1Grp_avg + phi1Grp_std],[iSubj,iSubj]+CpAdj(iComp),'-', 'LineWidth', 1, 'Color', [0.8 0.8 0.8,0.5])
            % scatter the median
            % scatter(phi1Grp_md,iSubj,30,'k','marker',marktyp{iComp},'LineWidth',1)
            if phi1Grp_avg>-pi/4 && phi1Grp_avg <pi/2
                scatter(phi1Grp_avg,iSubj+CpAdj(iComp),15,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)
            else
                scatter(phi1Grp_avg,iSubj+CpAdj(iComp),15,colorRGB_cp1(iComp,:),'marker','|','LineWidth',2)
            end
        end
    end
    
    % add one for overall results
    phiGrpMd = GroupData.DirErrTargSpdTAvg_40_2.phiGrpMd(iComp);
    phiGrpQat = GroupData.DirErrTargSpdTAvg_40_2.phiGrpQat(:,iComp);
    plot([phiGrpQat(1),phiGrpQat(2)],[14.5,14.5]+CpAdjPPL(iComp),'-', 'LineWidth', 1, 'Color', [0.8 0.8 0.8,0.5])
    scatter(phiGrpMd,14.5+CpAdjPPL(iComp),30,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)

    hold off
    xlim([-pi,pi]);
    xticks(-pi:pi/2:pi);
    xticklabels(rad2deg(-pi:pi/2:pi))
    ylim([0.5,15.5])
    yticks([1:13,14.5])
    yticklabels({'1','2','3','4','5','6','7','8','9','10','11','12','13','PPL'})
    xline(-pi:pi/2:pi,':')
    if iComp == 1
        ylabel('Subject')
        xlabel(xlb{1})
    end
    set(gca,'Fontsize',16)
end

%% generate param1 results
% iSubj = 1;
% iComp = 1;
iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,1,482,893]);
% % rr1_Avg = nan(SubjSize,length(CGrp)); rr1_Std = rr1_Avg; rrSf1_Avg = rr1_Avg; rrSf1_Std = rr1_Avg;
% rr1_Avg_Md = nan(1,length(CGrp));rrSf1_Avg_Md = rr1_Avg_Md;
% rr1_Avg_Qat = nan(2,length(CGrp)); rrSf1_Avg_Qat = rr1_Avg_Qat;
% rr2sf_pValue = rr1_Avg_Md;
% rr2sf_Stat = cell(1,length(CGrp));

iPara = 2;

for iComp = 1:length(CGrp)
    if iComp <=3
        subplot(2,1,1)
        title(CGrpTitleAll{1});
    else
        subplot(2,1,2)
        title(CGrpTitleAll{2});
    end
    hold on
    for iSubj = 1:SubjSize
        % first find the group of data
        phi1Grp_Avg1 = phi1Grp_Avg_All{iSubj}{iComp};
        iGrp = 1; % always consider the close to zero group first
        if ~ (phi1Grp_Avg1(iGrp)>-pi/4 && phi1Grp_Avg1(iGrp) <pi/2)
            continue
        end
        Param = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAll{iSubj}{iComp}(iPara,:);
        group = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAllGrpIdx{iSubj}{iComp};
        Param1 = Param(group == iGrp);
        % take the mean and std
        Param1_Avg = mean(Param1,'omitmissing');
        Param1_Std = std(Param1,'omitmissing');

        plot([Param1_Avg - Param1_Std, Param1_Avg + Param1_Std],[iSubj,iSubj]+CpAdj(iComp),'-', 'LineWidth', 1, 'Color', [0.8 0.8 0.8,0.5])
        scatter(Param1_Avg,iSubj+CpAdj(iComp),15,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)
        
        Param1_Avg11(iSubj) = Param1_Avg;
    end
    % summary the subject results

    Param1_Avg_Md1 = median(Param1_Avg11,'omitmissing');
    Param1_Avg_Qat1 = quantile(Param1_Avg11,[0.25,0.75]);

    plot([Param1_Avg_Qat1(1),Param1_Avg_Qat1(2)],[14.5,14.5]+CpAdjPPL(iComp),'-', 'LineWidth', 1, 'Color', [0.8 0.8 0.8,0.5])
    scatter(Param1_Avg_Md1,14.5+CpAdjPPL(iComp),30,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)

    hold off
    
    xlim([-pi/6,pi/6]);
    xticks(-pi/6:pi/12:pi/6);
    xticklabels(rad2deg(-pi/6:pi/12:pi/6))
    ylim([0.5,15.5])
    yticks([1:13,14.5])
    yticklabels({'1','2','3','4','5','6','7','8','9','10','11','12','13','PPL'})
    xline(-pi:pi/2:pi,':')
    if iComp == 1
        ylabel('Subject')
        xlabel(xlb{2})
    end
    set(gca,'Fontsize',16)

end

%% generate param1 results
% iSubj = 1;
% iComp = 1;
iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,1,482,893]);
% % rr1_Avg = nan(SubjSize,length(CGrp)); rr1_Std = rr1_Avg; rrSf1_Avg = rr1_Avg; rrSf1_Std = rr1_Avg;
% rr1_Avg_Md = nan(1,length(CGrp));rrSf1_Avg_Md = rr1_Avg_Md;
% rr1_Avg_Qat = nan(2,length(CGrp)); rrSf1_Avg_Qat = rr1_Avg_Qat;
% rr2sf_pValue = rr1_Avg_Md;
% rr2sf_Stat = cell(1,length(CGrp));

iPara = 2;

for iComp = 1:length(CGrp)
    if iComp <=3
        subplot(2,1,1)
        title(CGrpTitleAll{1});
    else
        subplot(2,1,2)
        title(CGrpTitleAll{2});
    end
    hold on
    for iSubj = 1:SubjSize
        % first find the group of data
        phi1Grp_Avg1 = phi1Grp_Avg_All{iSubj}{iComp};
        iGrp = 1; % always consider the close to zero group first
        if ~ (phi1Grp_Avg1(iGrp)>-pi/4 && phi1Grp_Avg1(iGrp) <pi/2)
            continue
        end
        Param = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAll{iSubj}{iComp}(iPara,:);
        group = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAllGrpIdx{iSubj}{iComp};
        Param1 = Param(group == iGrp);
        % take the mean and std
        Param1_Avg = mean(Param1,'omitmissing');
        Param1_Std = std(Param1,'omitmissing');

        plot([Param1_Avg - Param1_Std, Param1_Avg + Param1_Std],[iSubj,iSubj]+CpAdj(iComp),'-', 'LineWidth', 1, 'Color', [0.8 0.8 0.8,0.5])
        scatter(Param1_Avg,iSubj+CpAdj(iComp),15,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)
        
        Param1_Avg11(iSubj) = Param1_Avg;
    end
    % summary the subject results

    Param1_Avg_Md1 = median(Param1_Avg11,'omitmissing');
    Param1_Avg_Qat1 = quantile(Param1_Avg11,[0.25,0.75]);

    plot([Param1_Avg_Qat1(1),Param1_Avg_Qat1(2)],[14.5,14.5]+CpAdjPPL(iComp),'-', 'LineWidth', 1, 'Color', [0.8 0.8 0.8,0.5])
    scatter(Param1_Avg_Md1,14.5+CpAdjPPL(iComp),30,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)

    hold off
    
    xlim([-pi/6,pi/6]);
    xticks(-pi/6:pi/12:pi/6);
    xticklabels(rad2deg(-pi/6:pi/12:pi/6))
    ylim([0.5,15.5])
    yticks([1:13,14.5])
    yticklabels({'1','2','3','4','5','6','7','8','9','10','11','12','13','PPL'})
    xline(-pi:pi/2:pi,':')
    if iComp == 1
        ylabel('Subject')
        xlabel(xlb{2})
    end
    set(gca,'Fontsize',16)

end



%% 3. plot the median results for dc offset and amplitude, dir error
MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,1,482,893]);
% phi1Grp_avg_AllSubj = cell(1,length(CGrp));
phi1_Avg = nan(SubjSize,length(CGrp)); phi1_Std = phi1_Avg;
phiGrpMd = nan(1,length(CGrp)); phiGrpQat = nan(2,length(CGrp));
phiGrp_pValue = phiGrpMd;
phiGrp_stats = cell(1,length(CGrp));

phiGrpAvg = nan(1,length(CGrp)); phiGrpStd = nan(2,length(CGrp));
phiGrp_pValue_ttest = phiGrpAvg;
phiGrp_stats_ttest = cell(1,length(CGrp));
for iComp = 1:length(CGrp)
    if iComp <=3
        subplot(2,1,1)
        title(CGrpTitleAll{1});
    else
        subplot(2,1,2)
        title(CGrpTitleAll{2});
    end
    hold on
    for iSubj = 1:SubjSize
        % take the median and quantile
        phi1Grp_Avg1 = phi1Grp_Avg_All{iSubj}{iComp};
        phi1Grp_Std1 = phi1Grp_Std_All{iSubj}{iComp};
        % take the median that close to zero
        phi1Grp_avg = phi1Grp_Avg1(phi1Grp_Avg1>-pi/4 & phi1Grp_Avg1 <pi/2);
        phi1Grp_std = phi1Grp_Std1(phi1Grp_Avg1>-pi/4 & phi1Grp_Avg1 <pi/2);

        % phi1Grp_avg = rad2deg(phi1Grp_avg);
        % phi1Grp_std = rad2deg(phi1Grp_std);

        % plot the results
        if isempty(phi1Grp_avg)
            continue
        end
        phi1_Avg(iSubj,iComp) = phi1Grp_avg;
        phi1_Std(iSubj,iComp) = phi1Grp_std;
        % errorbar(iComp-0.1,phi1Grp_avg,phi1Grp_std,'Marker','.','MarkerSize',10,'Color',[0.7 0.7 0.7]);

        if iComp == 1
            ylabel(xlb{1})
            xlabel('Compare Group')
        end
        % save the median close to zero
        % phi1Grp_avg_AllSubj{iComp} = [phi1Grp_avg_AllSubj{iComp},phi1Grp_avg];
    end
    % get the median of this comp group
    % phiGrpMd1 = median(phi1_Avg(:,iComp),'omitmissing');
    % phiGrpQat1 = quantile(phi1_Avg(:,iComp),[0.25,0.75]);
    phiGrpAvg1 = mean(phi1_Std(:,iComp),'omitmissing');
    phiGrpStd1 = std(hi1_Std(:,iComp),'omitmissing');

    
    % do statistic
    [p,~,stats] = signrank(phi1_Avg(:,iComp),0,'tail','right');
    sigidx = sum(alphalist < p) + 1;
    text(iComp,deg2rad(25),stars{sigidx},'HorizontalAlignment','center',...
        'VerticalAlignment','bottom','FontSize',18,'Color','k');

    % just plot the median
    errorbar(iComp,phiGrpMd1,phiGrpMd1-phiGrpQat1(1),phiGrpQat1(2)-phiGrpMd1,...
        'Marker','.','MarkerSize',15,'Color','k');
    hold off

    phiGrpAvg(iComp) = phiGrpMd1;
    phiGrpStd(:,iComp) = phiGrpQat1';
    phiGrp_pValue_ttest(iComp) = p;
    phiGrp_stats_ttest{iComp} = stats;

end

% I also need to do each groups comparison -  I will do that later

subplot(2,1,1)
xlim([0.5,3.5])
xticks([1,2,3])
xticklabels({'Sta to 15','Sta to 30','Sta to 45'})
ylim(deg2rad([-5,35]))
yticks(deg2rad(-0:10:30))
yticklabels(-0:10:30)
% ylim([-60,90])
% yticks(-60:30:90)
% yticklabels(-60:30:90)
set(gca,'Fontsize',16)

subplot(2,1,2)
xlim([3.5,6.5])
xticks([4,5,6])
xticklabels({'15 to 30','45 to 15','30 to 45'})
ylim(deg2rad([-5,35]))
yticks(deg2rad(-0:10:30))
yticklabels(-0:10:30)
% ylim([-60,90])
% yticks(-60:30:90)
% yticklabels(-60:30:90)
set(gca,'Fontsize',16)

savefig(gcf,[ResultDir,'DirErr_CompWithFit_cshift_PhiLocSummary_Avg_Errorbar_OnlyPPL_Stat_1','.fig']);
savebigPNG(gcf, [ResultDir,'DirErr_CompWithFit_cshift_PhiLocSummary_Avg_Errorbar_OnlyPPL_Stat_1','.png']);

GroupData.DirErrTargSpdTAvg_40_2.phi_Avg = phi1_Avg;
GroupData.DirErrTargSpdTAvg_40_2.phi_Std = phi1_Std;
GroupData.DirErrTargSpdTAvg_40_2.phiGrpAvg = phiGrpAvg;
GroupData.DirErrTargSpdTAvg_40_2.phiGrpStd = phiGrpStd;
GroupData.DirErrTargSpdTAvg_40_2.phiGrp_pValue = phiGrp_pValue_ttest;
GroupData.DirErrTargSpdTAvg_40_2.phiGrp_stats = phiGrp_stats_ttest;

%% 3. plot the median results as the p value plots, together, for rotations, dir error
marktyp = {'o','+','diamond','o','diamond','+'};
CGrpTitleAll = {'Sta to Mov','Mov to Mov'};
CpAdj = [-0.2,0,0.2,-0.2,0,0.2];

iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,1,482,893]);
% iSubj = 1;
% iComp = 1;
phi1Grp_Avg_All = GroupData.DirErrTargSpdTAvg_40_2.phi1Grp_Avg_All;
phi1Grp_Std_All = GroupData.DirErrTargSpdTAvg_40_2.phi1Grp_Std_All;

for iComp = 1:length(CGrp)
    if iComp <=3
        subplot(2,1,1)
        title(CGrpTitleAll{1});
    else
        subplot(2,1,2)
        title(CGrpTitleAll{2});
    end
    hold on
    for iSubj = 1:13
        phi1 = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAll{iSubj}{iComp}(1,:);
        group = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAllGrpIdx{iSubj}{iComp};
        for iGrp = unique(group)
            phi1Grp = phi1(group == iGrp);
            phi1Grp(isnan(phi1Grp)) = [];
            phi1Grp_avg = wrapToPi(circ_mean(phi1Grp'));
            phi1Grp_std = wrapToPi(circ_std(phi1Grp'));
            % plot the quantile first
            plot([phi1Grp_avg - phi1Grp_std, phi1Grp_avg + phi1Grp_std],[iSubj,iSubj]+CpAdj(iComp),'-', 'LineWidth', 1, 'Color', [0.8 0.8 0.8,0.5])
            % scatter the median
            % scatter(phi1Grp_md,iSubj,30,'k','marker',marktyp{iComp},'LineWidth',1)
            if phi1Grp_avg>-pi/4 && phi1Grp_avg <pi/2
                scatter(phi1Grp_avg,iSubj+CpAdj(iComp),15,colorRGB_cp2(iComp,:),'marker','|','LineWidth',2)
            else
                scatter(phi1Grp_avg,iSubj+CpAdj(iComp),15,colorRGB_cp1(iComp,:),'marker','|','LineWidth',2)
            end
            % save the data
            phi1Grp_Avg_All{iSubj}{iComp}(iGrp) = phi1Grp_avg;
            phi1Grp_Std_All{iSubj}{iComp}(iGrp) = phi1Grp_std;
        end
    end

    hold off
    xlim([-pi,pi]);
    xticks(-pi:pi/2:pi);
    xticklabels(rad2deg(-pi:pi/2:pi))
    ylim([0.5,13.5])
    yticks(1:13)
    yticklabels({'1','2','3','4','5','6','7','8','9','10','11','12','13'})
    xline(-pi:pi/2:pi,':')
    if iComp == 1
        ylabel('Subject')
        xlabel(xlb{1})
    end
    set(gca,'Fontsize',16)
end
% savefig(gcf,[ResultDir,'DirErr_CompWithFit_cshift_PhiLocSummary_Avg_1','.fig']);
% savebigPNG(gcf, [ResultDir,'DirErr_CompWithFit_cshift_PhiLocSummary_Avg_1','.png']);
% GroupData.DirErrTargSpdTAvg_40_2.phi1Grp_Avg_All = phi1Grp_Avg_All;
% GroupData.DirErrTargSpdTAvg_40_2.phi1Grp_Std_All = phi1Grp_Std_All;


%% generate the fitting quality - r2 results
% iSubj = 1;
% iComp = 1;
iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[49,1,482,893]);
% rr1_Avg = nan(SubjSize,length(CGrp)); rr1_Std = rr1_Avg; rrSf1_Avg = rr1_Avg; rrSf1_Std = rr1_Avg;
rr1_Avg_Md = nan(1,length(CGrp));rrSf1_Avg_Md = rr1_Avg_Md;
rr1_Avg_Qat = nan(2,length(CGrp)); rrSf1_Avg_Qat = rr1_Avg_Qat;
rr2sf_pValue = rr1_Avg_Md;
rr2sf_Stat = cell(1,length(CGrp));

for iComp = 1:length(CGrp)
    if iComp <=3
        subplot(2,1,1)
        title(CGrpTitleAll{1});
    else
        subplot(2,1,2)
        title(CGrpTitleAll{2});
    end
    % for iSubj = 1:SubjSize
    %     % first find the group of data
    %     phi1Grp_Avg1 = phi1Grp_Avg_All{iSubj}{iComp};
    %     iGrp = 1; % always consider the close to zero group first
    %     if ~ (phi1Grp_Avg1(iGrp)>-pi/4 && phi1Grp_Avg1(iGrp) <pi/2)
    %         continue
    %     end
    %     rr = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAll{iSubj}{iComp}(end,:);
    %     rrSf = GroupData.DirErrTargSpdTAvg_40_2.fitPSfAllAll{iSubj}{iComp}(end,:);
    %     group = GroupData.DirErrTargSpdTAvg_40_2.fitPAllAllGrpIdx{iSubj}{iComp};
    %     rr1 = rr(group == iGrp);
    %     rrSf1 = rrSf(group == iGrp);
    %     % take the mean and std
    %     rr1_Avg(iSubj,iComp) = mean(rr1,'omitmissing');
    %     rr1_Std(iSubj,iComp) = std(rr1,'omitmissing');
    %     rrSf1_Avg(iSubj,iComp) = mean(rrSf1,'omitmissing');
    %     rrSf1_Std(iSubj,iComp) = std(rrSf1,'omitmissing');
    % 
    %     hold on
    %     errorbar(iComp-0.05,rr1_Avg(iSubj,iComp),rr1_Std(iSubj,iComp),'Marker','.','MarkerSize',10,'Color',[0.7 0.7 0.7])
    %     errorbar(iComp-0.1,rrSf1_Avg(iSubj,iComp),rrSf1_Std(iSubj,iComp),'Marker','o','MarkerSize',3,'Color',[0.7 0.7 0.7])
    %     hold off
    % end
    % summary the subject results

    rr1_Avg_Md1 = median(rr1_Avg(:,iComp),'omitmissing');
    rrSf1_Avg_Md1 = median(rrSf1_Avg(:,iComp),'omitmissing');
    rr1_Avg_Qat1 = quantile(rr1_Avg(:,iComp),[0.25,0.75]);
    rrSf1_Avg_Qat1 = quantile(rrSf1_Avg(:,iComp),[0.25,0.75]);

    hold on
    errorbar(iComp+0.1,rr1_Avg_Md1,rr1_Avg_Md1-rr1_Avg_Qat1(1),rr1_Avg_Qat1(2)-rr1_Avg_Md1,...
        'Marker','.','MarkerSize',15,'Color','k');
    errorbar(iComp-0.1,rrSf1_Avg_Md1,rrSf1_Avg_Md1-rrSf1_Avg_Qat1(1),rrSf1_Avg_Qat1(2)-rrSf1_Avg_Md1,...
        'Marker','o','MarkerSize',3,'Color',[0.7 0.7 0.7]);
    hold off
    
    % compare between observation and shuffle
    % do statistic
    [p,~,stats] = signrank(rr1_Avg(:,iComp),rrSf1_Avg(:,iComp),'tail','right');
    sigidx = sum(alphalist < p) + 1;
    text(iComp,0.85,stars{sigidx},'HorizontalAlignment','center',...
        'VerticalAlignment','bottom','FontSize',18,'Color','k');
    
    rr1_Avg_Md(iComp) = rr1_Avg_Md1;
    rrSf1_Avg_Md(iComp) = rrSf1_Avg_Md1;
    rr1_Avg_Qat(:,iComp) = rr1_Avg_Qat1';
    rrSf1_Avg_Qat(:,iComp) = rrSf1_Avg_Qat1';
    rr2sf_pValue(iComp) = p;
    rr2sf_Stat{iComp} = stats;
    
    if iComp == 1
        ylabel(xlb{5})
        xlabel('Compare Group')
    end

end

subplot(2,1,1)
xlim([0.5,3.5])
xticks([1,2,3])
xticklabels({'Sta to 15','Sta to 30','Sta to 45'})
ylim([0,1])
set(gca,'Fontsize',16)

subplot(2,1,2)
xlim([3.5,6.5])
xticks([4,5,6])
xticklabels({'15 to 30','45 to 15','30 to 45'})
ylim([0,1])
set(gca,'Fontsize',16)

savefig(gcf,[ResultDir,'DirErr_CompWithFit_cshift_RRSummary_Avg_Errorbar_phiGrp1_OnlyPPL_Stat_1','.fig']);
savebigPNG(gcf, [ResultDir,'DirErr_CompWithFit_cshift_RRSummary_Avg_Errorbar_phiGrp1_OnlyPPL_Stat_1','.png']);

GroupData.DirErrTargSpdTAvg_40_2.RR1_Avg_Md = rr1_Avg_Md;
GroupData.DirErrTargSpdTAvg_40_2.RRSf1_Avg_Md = rrSf1_Avg_Md;
GroupData.DirErrTargSpdTAvg_40_2.RR1_Avg_Qat = rr1_Avg_Qat;
GroupData.DirErrTargSpdTAvg_40_2.RRSf1_Avg_Qat = rrSf1_Avg_Qat;
GroupData.DirErrTargSpdTAvg_40_2.RR2sf_pValue = rr2sf_pValue;
GroupData.DirErrTargSpdTAvg_40_2.RR2sf_Stat = rr2sf_Stat;

%% 4. take the min to max
iFigAcc = iFigAcc +1;
figure(iFigAcc)
set(gcf,'Position',[72,303,581,504]);

LegTextCombine = [{'Stationary'},{'15°/s'},{'30°/s'},{'45°/s'}];

% iSubj = 1;
% iCond = 1;
AllM2M_Avg = zeros(13,4); AllM2M_Avg_Deg = AllM2M_Avg;
AllM2M_Std = zeros(13,4); AllM2M_Std_Deg = AllM2M_Std;
for iSubj = 1:13
    for iCond = 1:4
        SampYAll = DataAll1(iSubj).sbd.DirErrTargSpdT_40_2.YBoots{iCond}.SampYAve;
        % min
        AllMin = min(SampYAll,[],2);
        % max
        AllMax = max(SampYAll,[],2);
        % min to max
        AllM2M = AllMax - AllMin;
        % AllM2M_Avg = mean(AllM2M,'omitmissing');
        % AllM2M_Std = std(AllM2M,'omitmissing');
        AllM2M_Avg(iSubj,iCond) = circ_mean_nan(AllM2M);
        AllM2M_Std(iSubj,iCond) = circ_std_nan(AllM2M);
        AllM2M_Avg_Deg = rad2deg(AllM2M_Avg);
        AllM2M_Std_Deg = rad2deg(AllM2M_Std);
    end
end
% summary
AllM2M_Avg_Med = median(AllM2M_Avg);
AllM2M_Avg_Qat = quantile(AllM2M_Avg,[0.25,0.75]);
AllM2M_Avg_Med_Deg = rad2deg(AllM2M_Avg_Med);
AllM2M_Avg_Qat_Deg = rad2deg(AllM2M_Avg_Qat);

% plot the results
hold on
errorbar(repmat(0.9:3.9,13,1),AllM2M_Avg_Deg,AllM2M_Std_Deg,'Marker','.','MarkerSize',10,'Color',[0.7 0.7 0.7]);
errorbar(1.1:4.1,AllM2M_Avg_Med_Deg,AllM2M_Avg_Med_Deg-AllM2M_Avg_Qat_Deg(1,:),...
    AllM2M_Avg_Qat_Deg(2,:)-AllM2M_Avg_Med_Deg,'Marker','.','MarkerSize',15,'Color','k')
hold off

xlim([0.5,4.5])
xticks(1:4);
xticklabels(LegTextCombine);
ylim([0,60])
yticks(0:20:60)
xlabel('Target Speed, deg/s')
ylabel('Direction, deg')
set(gca,'FontSize',16)

savefig(gcf,[ResultDir,'Dir_Targ_min2max_All_Errorbar','.fig']);
savebigPNG(gcf, [ResultDir,'Dir_Targ_Spd_min2max_All_Errorbar','.png']);


