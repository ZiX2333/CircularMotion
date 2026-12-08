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

%% 1. compare the KL divergence within delay
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[-1919 228 1486 651]);
    iFig = 1;

    SaveName = [];
    SaveName = '/SacDir2EKL_Delay';

    for iCond = CondI
        klDivg = [];
        nexttile
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile; % This creates the (2,1) tile
        end
        for iSubj = 1:SubjSize
            vfPDFSamples = DataAll1(iSubj).sbd.vfPDFSamples;
            vfEstimate2 = []; vfEstimate2 = DataAll1(iSubj).sbd.vfEstimateEyeEnd(iCond,:);
            vfEstimate1 = []; vfEstimate1 = DataAll1(iSubj).sbd.vfEstimateEyeEnd(1,:);
            klDivg(iSubj,:) = circ_kldivergence(vfEstimate2,vfEstimate1,vfPDFSamples);
            DataAll1(iSubj).klDivgEyeEnd(iCond,:) = klDivg(iSubj,:);
            p2 = polarplot(vfPDFSamples,klDivg(iSubj,:),'LineWidth',1,'Color',colorRGB1(iCond,:));
            hold on
        end
        klDivgAve(iCond,:) = mean(klDivg);
        klDivgSE(iCond,:) = std(klDivg)/sqrt(SubjSize);
        polarplot(-pi:pi/50:pi,zeros(size(-pi:pi/50:pi)),'LineWidth',1,'Color','k')
        polarplot(vfPDFSamples,klDivgAve(iCond,:),'LineWidth',2,'Color',colorRGB2(iCond,:));
        polarplot(vfPDFSamples,klDivgAve(iCond,:)-klDivgSE(iCond,:) ,'LineWidth',2,'Color',colorRGB2(iCond,:),'LineStyle','--');
        polarplot(vfPDFSamples,klDivgAve(iCond,:)+klDivgSE(iCond,:) ,'LineWidth',2,'Color',colorRGB2(iCond,:),'LineStyle','--');
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',14)
        rlim([-0.15,0.2])
    end
    % sgtitle([TitleName, ' Subj ', userID],'FontSize',15)
%     saveas(gcf,[ResultDir,SaveName,CondName,'.fig'])
% end


%% 2. compare the KL divergence across diff speed within same direction
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[-1919 228 1486 651]);
    iFig = 1;

    SaveName = [];
    SaveName = '/SacDir2EKLComp';

    vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;

    for iDir = 1:size(CondIComp,1)
        nexttile
        for iCond = CondIComp(iDir,:)
            polarplot(-pi:pi/50:pi,zeros(size(-pi:pi/50:pi)),'LineWidth',1,'Color','k')
            hold on
            polarplot(vfPDFSamples,klDivgAve(iCond,:),'LineWidth',2,'Color',colorRGB2(iCond,:));
            polarplot(vfPDFSamples,klDivgAve(iCond,:)-klDivgSE(iCond,:) ,'LineWidth',2,'Color',colorRGB2(iCond,:),'LineStyle','--');
            polarplot(vfPDFSamples,klDivgAve(iCond,:)+klDivgSE(iCond,:) ,'LineWidth',2,'Color',colorRGB2(iCond,:),'LineStyle','--');
        end
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',14)
        rlim([-0.1,0.15])

    end
    hold off
    % sgtitle([TitleName, ' Subj ', userID],'FontSize',15)
    saveas(gcf,[ResultDir,SaveName,CondName,'.fig'])
end

%% 3. plot the linear regression of all subject's RT in each plots with the new method
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacEndErr_RT_DiffMethd';
    MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};
    RTAllCondi = cell(size(CondI)); EndErrAllCondi = cell(size(CondI));
    for iCond = CondI
        nexttile;
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile;
        end
        XVAll = []; YVAll = [];  XLim = [-250,250]; YLim = [-pi/2,pi/2];
        hold on
        for iSubj = 1:SubjSize
            CurXVAll = []; CurXV = [];  CurYVAll = []; CurYV = [];
            datas1 = [];
            datas1 = find([DataAll1(iSubj).Dataf1.TarDir1] == iCond & ([DataAll1(iSubj).Dataf1.TrialStatus] == 1 |...
                [DataAll1(iSubj).Dataf1.TrialStatus] == 5));
            CurXVAll = DataAll1(iSubj).sbd.SacRTGoc1DeSta;
            CurXV = CurXVAll(datas1);
            CurYVAll = DataAll1(iSubj).sbd.SacEndErrAng2ESignDeSta;
            CurYV = CurYVAll(datas1);

            scatter(CurXV,CurYV,'Marker',MarkType{iSubj},'MarkerEdgeColor',colorRGB(iCond,:),'LineWidth',1);

            XVAll = [XVAll,CurXV];
            YVAll = [YVAll,CurYV];
        end
        RTAllCondi{iCond} = XVAll;
        EndErrAllCondi{iCond} = YVAll;
        title(LegText{iCond},'FontWeight','normal')
        ylim(YLim);
        yticks([-pi/2,-pi/3,-pi/6,0,pi/6,pi/3,pi/2]);
        yticklabels({-90,-60,-30,0,30,60,90});
        xlim(XLim)

        % Classic regression fitting
        XDots = linspace(min(XVAll), max(XVAll), 100)';
        RTErrMdl = fitlm(XVAll,YVAll);
        [YPred1, ~] = predict(RTErrMdl, XDots);
        hline1 = plot(XDots, YPred1,'b--','linewidth',2);
        r21 = RTErrMdl.Rsquared.Ordinary;
        pval2 = RTErrMdl.Coefficients.pValue(2);
        legendStr1 = sprintf('Classic: R^2 = %.2f, p = %.2f', r21, pval2);

        % Robust regression fitting
        RTErrRbstMdl = fitlm(XVAll,YVAll,'RobustOpts','on');
        [YPred2, ~] = predict(RTErrRbstMdl, XDots);
        hline2 = plot(XDots, YPred2,'r--','linewidth',2);
        r22 = RTErrRbstMdl.Rsquared.Ordinary;
        pval2 = RTErrRbstMdl.Coefficients.pValue(2);
        legendStr2 = sprintf('Robust: R^2 = %.2f, p = %.2f', r22, pval2);

        % GMM cluster 95% fitting
        gm = fitgmdist([XVAll;YVAll]', 1);
        D = mahal(gm,[XVAll;YVAll]');  % Squared Mahalanobis distance
        % 95% ellipse threshold for 2D
        thresh = chi2inv(0.95, 2);
        inliers = D < thresh;
        RTErrGMMMdl = fitlm(XVAll(inliers), YVAll(inliers));
        [YPred3, ~] = predict(RTErrGMMMdl, XDots);
        hline3 = plot(XDots, YPred3,'g--','linewidth',2);
        r23 = RTErrGMMMdl.Rsquared.Ordinary;
        pval2 = RTErrGMMMdl.Coefficients.pValue(2);
        legendStr3 = sprintf('GMM: R^2 = %.2f, p = %.2f', r23, pval2);
        % plot the 95% ellipse
        error_ellipseJPM([XVAll;YVAll]', 0.95, 'k');

        legend([hline1,hline2,hline3], {legendStr1,legendStr2,legendStr3}, 'Location', 'southwest','box','off','AutoUpdate','off');
        yline(0,':',LineWidth=1.5)
        if iCond == 1
            xlabel('RT-Sta, ms'); ylabel('Ending Error-Sta, deg')
        end
        hold off
        set(gca,'FontSize',14)
    end
    saveas(gcf,[ResultDir,SaveName,CondName,'.fig'])
end

%% 4. plot the linear regression of all subject's RT in each plots with the linear mixed model
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacEndErr_RT_LME';
    MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};
    RTAllCondi = cell(size(CondI)); EndErrAllCondi = cell(size(CondI));
    for iCond = CondI
        nexttile;
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile;
        end
        XVAll = []; YVAll = []; XLim = [-250,250]; YLim = [-pi/2,pi/2]; SubjID = [];
        hold on
        for iSubj = 1:SubjSize
            CurXVAll = []; CurXV = [];  CurYVAll = []; CurYV = [];
            datas1 = [];
            datas1 = find([DataAll1(iSubj).Dataf1.TarDir1] == iCond & ([DataAll1(iSubj).Dataf1.TrialStatus] == 1 |...
                [DataAll1(iSubj).Dataf1.TrialStatus] == 5));
            CurXVAll = DataAll1(iSubj).sbd.SacRTGoc1DeSta;
            CurXV = CurXVAll(datas1);
            CurYVAll = DataAll1(iSubj).sbd.SacEndErrAng2ESignDeSta;
            CurYV = CurYVAll(datas1);

            scatter(CurXV,CurYV,'Marker',MarkType{iSubj},'MarkerEdgeColor',colorRGB(iCond,:),'LineWidth',1);

            XVAll = [XVAll,CurXV];
            YVAll = [YVAll,CurYV];
            SubjID = [iSubj*ones(size(CurXV)),SubjID];
        end
        RTAllCondi{iCond} = XVAll;
        EndErrAllCondi{iCond} = YVAll;

        % fitlme fit linear mixed effects model
        tbl = table(XVAll', YVAll', SubjID');
        XDots = linspace(min(XVAll), max(XVAll), 100)';
        lme = fitlme(tbl, 'Var2 ~ Var1 + (Var1|Var3)');
        for iSubj = 1:SubjSize
            tblPred = table(XDots, repmat(iSubj, size(XDots)));
            tblPred.Properties.VariableNames = {'Var1', 'Var3'};
            [YPred1, ~] = predict(lme, tblPred);
            hline1 = plot(XDots, YPred1,'k--','linewidth',1);
        end
        r21 = 1 - (lme.SSE / lme.SST);
        pval2 = lme.Coefficients.pValue(2);
        legendStr1 = sprintf('LME: R^2 = %.2f, p = %.2f', r21, pval2);

        title(LegText{iCond},'FontWeight','normal')
        ylim(YLim);
        yticks([-pi/2,-pi/3,-pi/6,0,pi/6,pi/3,pi/2]);
        yticklabels({-90,-60,-30,0,30,60,90});
        xlim(XLim)
        legend(hline1, legendStr1, 'Location', 'southwest','box','off','AutoUpdate','off');
        yline(0,':',LineWidth=1.5)
        if iCond == 1
            xlabel('RT-Sta, ms'); ylabel('Ending Error-Sta, deg')
        end
        hold off
        set(gca,'FontSize',14)
    end
    saveas(gcf,[ResultDir,SaveName,CondName,'.fig'])
end


%% 5. find the significant part and plot all the subjects data together
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacEndErr_Tar_2E_XY_Norm_BootS_Shuff_Marked_Comp_2Shuff_AllSubj';
    for iCond = CondI
        nexttile;
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile;
        end
        hold on
        SampYAveAveAll = []; SampXAveAveAll = [];
        for iSubj = 1:SubjSize
            SacEndErrAngBootS = DataAll1(iSubj).sbd.SacEndErrAngBootS;
            SacEndErrAngShuff = DataAll1(iSubj).sbd.SacEndErrAngShuff;

            % load the bootstrap result
            SampXAveAve = SacEndErrAngBootS(iCond).SampXAveAve;
            SampYAveAve = SacEndErrAngBootS(iCond).SampYAveAve;
            SampYLCI95 = SacEndErrAngBootS(iCond).SampYCI95(1,:);
            SampYUCI95 = SacEndErrAngBootS(iCond).SampYCI95(2,:);
            SampYUCI95Ave = SampYUCI95 - SampYAveAve;
            SampYLCI95Ave = SampYAveAve - SampYLCI95;
            % load the shuff result for the future comparision
            ShuffYAveAve = SacEndErrAngShuff(iCond).ShuffYAveAve;
            SampYAveAve = SampYAveAve-ShuffYAveAve;

            % use boundedline to plot which can also skip the nan point
            [hl,hp] = boundedline(SampXAveAve,SampYAveAve,[SampYLCI95Ave;SampYUCI95Ave]');
            set(hl,'color',colorRGB(iCond,:),'LineStyle','none','LineWidth',2);
            set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0.3,'EdgeColor','none')

        end
        for iSubj = 1:SubjSize
            SacEndErrAngBootS = DataAll1(iSubj).sbd.SacEndErrAngBootS;
            SacEndErrAngShuff = DataAll1(iSubj).sbd.SacEndErrAngShuff;

            % load the bootstrap result
            SampXAveAve = SacEndErrAngBootS(iCond).SampXAveAve;
            SampYAveAve = SacEndErrAngBootS(iCond).SampYAveAve;
            % Load the comparision result
            Samp2Shuff95 = SacEndErrAngShuff(iCond).Samp2Shuff95;
            % load the shuff result for the future comparision
            ShuffYAveAve = SacEndErrAngShuff(iCond).ShuffYAveAve;
            SampYAveAve = SampYAveAve-ShuffYAveAve;

            plot(SampXAveAve,SampYAveAve,'color',colorRGB(iCond,:),'LineStyle','-','LineWidth',2)

            % mark the above part
            MarkC = [205, 45, 48]/255;
            % Find starts and ends of blocks of 95% CI
            starts = find(diff([0, Samp2Shuff95]) == 1);
            ends = find(diff([Samp2Shuff95, 0]) == -1);
            % also include the data between starts and starts-1
            for iChunk = 1:length(starts)
                %plot 95% first
                starts(iChunk) = max(1,starts(iChunk));
                ends(iChunk) = min(length(SampXAveAve),ends(iChunk));
                plot(SampXAveAve(starts(iChunk):ends(iChunk)),SampYAveAve(starts(iChunk):ends(iChunk)),...
                    '-','Color',colorRGB2(iCond,:),'LineWidth',4);
            end
        end

        xticks([0,pi/2,pi,3*pi/2,2*pi+0.01]);
        % xticklabels({'pi/2','pi','3*pi/2',0,'pi/2'})
        xticklabels({'90','180','270','0','90'});
        ylim([-pi/4,pi/4]);
        yticks([-pi/4,-pi/6,-pi/12,0,pi/12,pi/6,pi/4]);
        % yticklabels({'-pi/9',0,'pi/9'});
        yticklabels({-45,-30,-15,0,15,30,45});
        if iCond == 1
            xlabel('Target Direction at Sacc End')
            ylabel('Sacc End Direction Difference - Sta')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',14)
    end
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end


%% 6. find the significant part and plot all the subjects data together with mean value across
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacEndErr_Tar_2E_XY_Norm_BootS_Shuff_Marked_Comp_2Shuff_AllSubj_Ave';
    SampXAveAveAllAve = [];
    SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    for iCond = CondI
        nexttile;
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile;
        end
        hold on
        SampYAveAveAll = []; SampXAveAveAll = [];
        for iSubj = 1:SubjSize
            SacEndErrAngBootS = DataAll1(iSubj).sbd.SacEndErrAngBootS;
            SacEndErrAngShuff = DataAll1(iSubj).sbd.SacEndErrAngShuff;

            % load the bootstrap result
            SampXAveAve = SacEndErrAngBootS(iCond).SampXAveAve;
            SampYAveAve = SacEndErrAngBootS(iCond).SampYAveAve;
            SampYLCI95 = SacEndErrAngBootS(iCond).SampYCI95(1,:);
            SampYUCI95 = SacEndErrAngBootS(iCond).SampYCI95(2,:);
            SampYUCI95Ave = SampYUCI95 - SampYAveAve;
            SampYLCI95Ave = SampYAveAve - SampYLCI95;
            % load the shuff result for the future comparision
            ShuffYAveAve = SacEndErrAngShuff(iCond).ShuffYAveAve;
            SampYAveAve = SampYAveAve-ShuffYAveAve;

            % use boundedline to plot which can also skip the nan point
            [hl,hp] = boundedline(SampXAveAve,SampYAveAve,[SampYLCI95Ave;SampYUCI95Ave]');
            set(hl,'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',2);
            set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha','0','EdgeColor','none')

            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
        end

        % plot all subject's data
        SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
        SampYAveAveAllAve(iCond,:) = circ_mean_nan(SampYAveAveAll);
        SampYAveAveAllStd(iCond,:) = circ_std_nan(SampYAveAveAll);
        SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllSE(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        xlim([0,2*pi+0.01])
        xticks([0,pi/2,pi,3*pi/2,2*pi]);
        % xticklabels({'pi/2','pi','3*pi/2',0,'pi/2'})
        xticklabels({'90','180','270','0','90'});
        ylim([-pi/4,pi/4]);
        yticks([-pi/4,-pi/6,-pi/12,0,pi/12,pi/6,pi/4]);
        % yticklabels({'-pi/9',0,'pi/9'});
        yticklabels({-45,-30,-15,0,15,30,45});
        if iCond == 1
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Sacc End Direction Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

    end
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end

%% 7. plot the ave ending error in polar plot
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = '/SacEndErr_Tar_2E_XY_Norm_BootS_Shuff_Marked_Comp_2Shuff_AllSubj_Ave_Polar';

    for iDir = 1:2
        subplot(1,2,iDir)
        hl = [];
        for iCond = CondIComp(iDir,2:end)
            % plot the result saved above
            % use boundedline to plot which can also skip the nan point
            % need to flip the stationary in CW condition
            CurX = [];
            CurX = mod(SampXAveAveAllAve(iCond,:)+pi/2,2*pi); RearD1 = []; RearD2 = [];
            RearD1 = SampYAveAveAllAve(iCond,1);
            RearD2 = SampYAveAveAllSE(iCond,1);
            polarplot([CurX,CurX(1)],[SampYAveAveAllAve(iCond,:),RearD1],'color',colorRGB(iCond,:),'LineStyle','-','LineWidth',2);
            hold on
            polarplot([CurX,CurX(1)],[SampYAveAveAllAve(iCond,:)-SampYAveAveAllSE(iCond,:),RearD1-RearD2],...
                'color',[colorRGB1(iCond,:),0.3],'LineStyle','-','LineWidth',2);
            polarplot([CurX,CurX(1)],[SampYAveAveAllAve(iCond,:)+SampYAveAveAllSE(iCond,:),RearD1+RearD2],...
                'color',[colorRGB1(iCond,:),0.3],'LineStyle','-','LineWidth',2);
        end

        polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)

        hold off

        rlim([-pi/12,pi/12]);
        rticks([-pi/18,0,pi/18])
        rticklabels({'-10°','0°','10°'})

        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',16)
    end
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end

%% 8. plot the ending error distribution, ksdensity for each subject and then ave across
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacEndErr_KSDst_AllSubj';
    SampXAveAveAllAve = [];
    SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    XGrid = linspace(-60,60,100);
    for iCond = CondI
        nexttile;
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile;
        end
        hold on
        SampYAveAveAll = []; SampXAveAveAll = [];
        density_matrix = nan(SubjSize,length(XGrid));
        for iSubj = 1:SubjSize
            datas1 = [];
            datas1 = find([DataAll1(iSubj).Dataf1.TarDir1] == iCond & ([DataAll1(iSubj).Dataf1.TrialStatus] == 1 |...
                [DataAll1(iSubj).Dataf1.TrialStatus] == 5));
            XV = DataAll1(iSubj).sbd.SacEndErrAng2ESignDeSta(datas1);
            % remove the mean value
            XV = rad2deg(XV - circ_mean_nan(XV'));
            % do the ksdensity
            [f,xi] = ksdensity(XV,XGrid);
            density_matrix(iSubj, :) = f;
            plot(XGrid,f,'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1.5)
        end
        mean_density = mean(density_matrix, 1);
        SE_density = std(density_matrix, 1)/sqrt(SubjSize);
        [hl,hp] = boundedline(XGrid,mean_density,SE_density);
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        skewness(mean_density)

        xlim([-60,60])
        xticks(-60:30:60)
        ylim([0,0.15])
        xline(0,'k--','LineWidth',1.5)
        hold off

        if iCond == 1
            xlabel('Saccade Ending Error, deg')
            ylabel('Density')
        end

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',16)

    end
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end

%% 9. plot the pre saccadic pursuit velocity dist
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = '/PreSaccSmpLVel_SacEndErr2E';

    for iCond = CondI
        h1 = []; h2 = [];
        nexttile
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile; % This creates the (2,1) tile
        end
        SmPLVelAllGrpAveLQ = []; SmPLVelAllGrpAveHQ = []; EndErrGrpAveLQ = []; EndErrGrpAveHQ = [];
        hold on
        for iSubj = 1:SubjSize
            SmPLVelAllGrpAve = DataAll1(iSubj).sbd.SmPLVelAllGrpAve0{iCond};
            SmPTime = -size(SmPLVelAllGrpAve,2):-1;
            plot(SmPTime,SmPLVelAllGrpAve(1,:),'color',[0.86,0.86,0.86],'LineStyle','-','LineWidth',1)
            plot(SmPTime,SmPLVelAllGrpAve(4,:),'color',[colorRGB1(iCond,:),0.3],'LineStyle','-','LineWidth',1)
            SmPLVelAllGrpAveLQ = [SmPLVelAllGrpAveLQ; SmPLVelAllGrpAve(1,:)];
            SmPLVelAllGrpAveHQ = [SmPLVelAllGrpAveHQ; SmPLVelAllGrpAve(4,:)];
        end
        SmPLVelAllGrpAveLQAve = mean(SmPLVelAllGrpAveLQ);
        SmPLVelAllGrpAveLQSE = std(SmPLVelAllGrpAveLQ)/sqrt(SubjSize);
        SmPLVelAllGrpAveHQAve = mean(SmPLVelAllGrpAveHQ);
        SmPLVelAllGrpAveHQSE = std(SmPLVelAllGrpAveHQ)/sqrt(SubjSize);

        % for lower bound
        [h1,hp] = boundedline(SmPTime,SmPLVelAllGrpAveLQAve,SmPLVelAllGrpAveLQSE);
        set(h1,'color',[0,0,0],'LineStyle','-','LineWidth',2,'Marker','none');
        set(hp,'FaceColor',[0,0,0],'FaceAlpha',0.3,'EdgeColor','none')

        [h2,hp] = boundedline(SmPTime,SmPLVelAllGrpAveHQAve,SmPLVelAllGrpAveHQSE);
        set(h2,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2,'Marker','none');
        set(hp,'FaceColor',colorRGB(iCond,:),'FaceAlpha',0.3,'EdgeColor','none')

        ylim([0,30])

        if iCond == 1
            xlabel('Pre Interceptive Saccade Time, ms')
            ylabel('Pursuit Linear Vel, deg/s')
        end
        legend([h1,h2],{'LQ','HQ'},'Box','off','Location','northwest','FontSize',15);

        hold off

        set(gca,'FontSize',16)
        title(LegText{iCond},'FontWeight','normal')
    end

    saveas(gcf,[ResultDir,SaveName,CondName,'.fig'])
end

%% 10 plot the post saccadic pursuit velocity
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
iFigAcc = iFigAcc+1;
figure(iFigAcc)
set(gcf,'Position',[31,228,1486,712]);
SaveName = [];
SaveName = '/PostSaccSmpLVel_SacEndErr2E';

for iCond = CondI
    h1 = []; h2 = [];
    nexttile
    if iCond == 5
        set(gca, 'Visible', 'off'); % This hides the (2,1) tile
        nexttile; % This creates the (2,1) tile
    end
    SmPLVelAllGrpAveLQ = []; SmPLVelAllGrpAveHQ = []; EndErrGrpAveLQ = []; EndErrGrpAveHQ = [];
    hold on
    for iSubj = 1:SubjSize
        SmPLVelAllGrpAve = DataAll1(iSubj).sbd.SmPA2LVelAllGrpAve{iCond};
        SmPTime = 1:length(SmPLVelAllGrpAve);
        plot(SmPTime,SmPLVelAllGrpAve(1,:),'color',[0.86,0.86,0.86],'LineStyle','-','LineWidth',1)
        plot(SmPTime,SmPLVelAllGrpAve(4,:),'color',[colorRGB1(iCond,:),0.3],'LineStyle','-','LineWidth',1)
        SmPLVelAllGrpAveLQ = [SmPLVelAllGrpAveLQ; SmPLVelAllGrpAve(1,:)];
        SmPLVelAllGrpAveHQ = [SmPLVelAllGrpAveHQ; SmPLVelAllGrpAve(4,:)];
        EndErrGrpAveLQ = [EndErrGrpAveLQ, DataAll1(iSubj).sbd.EndErrGrpAve{iCond}(1)];
        EndErrGrpAveHQ = [EndErrGrpAveHQ, DataAll1(iSubj).sbd.EndErrGrpAve{iCond}(4)];
    end
    SmPLVelAllGrpAveLQAve = mean(SmPLVelAllGrpAveLQ);
    SmPLVelAllGrpAveLQSE = std(SmPLVelAllGrpAveLQ)/sqrt(SubjSize);
    SmPLVelAllGrpAveHQAve = mean(SmPLVelAllGrpAveHQ);
    SmPLVelAllGrpAveHQSE = std(SmPLVelAllGrpAveHQ)/sqrt(SubjSize);
    EndErrGrpAveLQAve = circ_mean_nan(EndErrGrpAveLQ');
    EndErrGrpAveHQAve = circ_mean_nan(EndErrGrpAveHQ');

    % for lower bound
    [h1,hp] = boundedline(SmPTime,SmPLVelAllGrpAveLQAve,SmPLVelAllGrpAveLQSE);
    set(h1,'color',[0,0,0],'LineStyle','-','LineWidth',2,'Marker','none');
    set(hp,'FaceColor',[0,0,0],'FaceAlpha',0.3,'EdgeColor','none')

    [h2,hp] = boundedline(SmPTime,SmPLVelAllGrpAveHQAve,SmPLVelAllGrpAveHQSE);
    set(h2,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2,'Marker','none');
    set(hp,'FaceColor',colorRGB(iCond,:),'FaceAlpha',0.3,'EdgeColor','none')

    ylim([-10,40])

    if iCond == 1
        xlabel('Post Interceptive Saccade Time, ms')
        ylabel('Pursuit Linear Vel, deg/s')
    end
    legend([h1,h2],{['LQ: ',num2str(rad2deg(EndErrGrpAveLQAve),'%.2f')],...
        ['HQ: ',num2str(rad2deg(EndErrGrpAveHQAve),'%.2f')]},'Box','off','Location','southeast','FontSize',15);

    hold off

    set(gca,'FontSize',15)
    title(LegText{iCond},'FontWeight','normal')
end

saveas(gcf,[ResultDir,SaveName,CondName,'.fig'])
% end






