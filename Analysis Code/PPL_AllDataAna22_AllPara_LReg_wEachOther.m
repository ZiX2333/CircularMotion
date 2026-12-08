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
%   Plot the Correlation between RT and Ang Err and Amp Err, linear first
%   then cross correlation..
%   Add the function plots for Bootstap method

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
SpdName = [{'Stationary'},{'15'},{'30'},{'45'}];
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

%% 1, Linear regression between Ang Err and Amp Err
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = 'AngErr_AmpErr_LReg_Comb_DeSta_Cen';

    for iCond = CondIComp(1,2:end)
        nexttile;
        AmpErrAllSubjY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        AngErrAllSubjY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AngErrAveY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);
        
        hold on
        % Do the linear regression between Amp and Ang Err per each subj
        % for iSubj = 1:SubjSize
        %     scatter(AmpErrAllSubjY(iSubj,:),AngErrAllSubjY(iSubj,:),'Marker',MarkType{iSubj},...
        %         'MarkerEdgeColor',colorRGB1(iCond,:),'LineWidth',0.7,'MarkerEdgeAlpha',0.8);
        %     [StatResult,~] = F_FitLinearR_notxt(AmpErrAllSubjY(iSubj,:),AngErrAllSubjY(iSubj,:));
        %     AngErrAmpErrLReg_Stat_AllSubj(iSubj) = StatResult;
        % end

        % % plot the average result
        % scatter(AmpErrAveY,AngErrAveY,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        plot(AmpErrAveY,AngErrAveY,'k-','MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(AmpErrAveY,AngErrAveY,[1.5 1.8],[deg2rad(10),deg2rad(15)]);
        AngErrAmpErrLReg_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('Amp Err, DeSta, Cen, Comb')
            ylabel('Ang Err, DeSta, Cen, Comb')
        end
        xlim(ylimAmpErrdeMeanCen);
        ylim(ylimAngErrdeMeanCen); yticks(deg2rad(-30:15:30)); yticklabels(-30:15:30)
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        hold off
    end
    GroupData.AngErrAmpErrLReg_Stat.AngErrAmpErrLReg_Stat_AllSubj = AngErrAmpErrLReg_Stat_AllSubj;
    GroupData.AngErrAmpErrLReg_Stat.AngErrAmpErrLReg_Stat_Ave = AngErrAmpErrLReg_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 1.1, Linear regression between Ang Err and Amp Err, with 90° phase shift
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = 'AngErr_AmpErr_LReg_Comb_DeSta_Cen';

    for iCond = CondIComp(1,2:end)
        nexttile;
        TargLocX = GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllAve(iCond,1:end-1);
        TargLocX1 = wrapTo2Pi(TargLocX+pi/2);
        [TargLocX2,I] = sort(TargLocX1);

        AmpErrAllSubjY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        % AmpErrAllSubjY = AmpErrAllSubjY(:,I);
        % AmpErrAveY = AmpErrAveY(:,I);

        AngErrAllSubjY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AngErrAveY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        AngErrAllSubjY = AngErrAllSubjY(:,I);
        AngErrAveY = AngErrAveY(:,I);
        
        hold on
        % Do the linear regression between Amp and Ang Err per each subj
        % for iSubj = 1:SubjSize
        %     scatter(AmpErrAllSubjY(iSubj,:),AngErrAllSubjY(iSubj,:),'Marker',MarkType{iSubj},...
        %         'MarkerEdgeColor',colorRGB1(iCond,:),'LineWidth',0.7,'MarkerEdgeAlpha',0.8);
        %     [StatResult,~] = F_FitLinearR_notxt(AmpErrAllSubjY(iSubj,:),AngErrAllSubjY(iSubj,:));
        %     AngErrAmpErrLReg_Stat_AllSubj(iSubj) = StatResult;
        % end

        % % plot the average result
        scatter(AmpErrAveY,AngErrAveY,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        % plot(AmpErrAveY,AngErrAveY,'k-','MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(AmpErrAveY,AngErrAveY,[1.5 1.8],[deg2rad(10),deg2rad(15)]);
        AngErrAmpErrLReg_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('Amp Err, DeSta, Cen, Comb')
            ylabel('Ang Err, DeSta, Cen, Comb')
        end
        xlim(ylimAmpErrdeMeanCen);
        ylim(ylimAngErrdeMeanCen); yticks(deg2rad(-30:15:30)); yticklabels(-30:15:30)
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        hold off
    end
    % GroupData.AngErrAmpErrLReg_Stat.AngErrAmpErrLReg_Stat_AllSubj = AngErrAmpErrLReg_Stat_AllSubj;
    % GroupData.AngErrAmpErrLReg_Stat.AngErrAmpErrLReg_Stat_Ave = AngErrAmpErrLReg_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 1.2, Linear regression between Amp Err in saccade and target direction
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = 'AmpErr_Targ_Sacc_LReg_Comb_DeSta_Cen';

    for iCond = CondIComp(1,2:end)
        nexttile;
        AmpErrAllSubjY_Targ = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY_Targ = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        AmpErrAllSubjY_Sacc = GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY_Sacc = GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);
        
        hold on
        % % plot the average result
        scatter(AmpErrAveY_Targ,AmpErrAveY_Sacc,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        plot(AmpErrAveY_Targ,AmpErrAveY_Sacc,'k-','MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(AmpErrAveY_Targ,AmpErrAveY_Sacc,[1.5 1.8],[deg2rad(10),deg2rad(15)]);
        AmpErrLReg_Targ_Eye_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('Amp Err, DeSta, Cen, Comb')
            ylabel('Ang Err, DeSta, Cen, Comb')
        end
        xlim(ylimAmpErrdeMeanCen);
        ylim(ylimAmpErrdeMeanCen); 
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        hold off

    end
    GroupData.AmpErrLReg_Targ_Sacc_Stat.AmpErrLReg_Targ_Eye_Stat_Ave = AmpErrLReg_Targ_Eye_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 1.3, Linear regression between Ang Err in saccade and target direction
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = 'AngErr_Targ_Sacc_LReg_Comb_DeSta_Cen';

    for iCond = CondIComp(1,2:end)
        nexttile;
        AngErrAllSubjY_Targ = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AngErrAveY_Targ = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        AngErrAllSubjY_Sacc = GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AngErrAveY_Sacc = GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);
        
        hold on
        % % plot the average result
        scatter(AngErrAveY_Targ,AngErrAveY_Sacc,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        plot(AngErrAveY_Targ,AngErrAveY_Sacc,'k-','MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(AngErrAveY_Targ,AngErrAveY_Sacc,deg2rad([20,20]),[deg2rad(10),deg2rad(15)]);
        AngErrLReg_Targ_Eye_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('DRRE, Target')
            ylabel('DRRE, Saccade')
        end
        xlim(ylimAngErrdeMeanCen); xticks(deg2rad(-30:15:30)); xticklabels(-30:15:30)
        ylim(ylimAngErrdeMeanCen); yticks(deg2rad(-30:15:30)); yticklabels(-30:15:30)
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        hold off

    end
    GroupData.AngErrLReg_Targ_Sacc_Stat.AngErrLReg_Targ_Eye_Stat_Ave = AngErrLReg_Targ_Eye_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 1.4, Linear regression between Ang Err and KLD
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = 'AngErr_Targ_Sacc_LReg_Comb_DeSta_Cen';

    % first downsample the KLD
    KLDX = rad2deg(GroupData.klDivgEyeEndVel.vfPDFSamples);
    DRREX = rad2deg(GroupData.AngErrEyeSpdBootSDeStaCen.SampXAveAveAllAve(2,:));
    KLDX_Slct_idx = zeros(size(DRREX));
    for i = 1:length(DRREX)
        [~,KLDX_Slct_idx(i)] = min(abs(KLDX - DRREX(i)));
    end

    DRREX = GroupData.AngErrEyeSpdBootSDeStaCen.SampXAveAveAllAve(2,:);
    DRREX = wrapTo2Pi(DRREX + pi/2);
    [~,idx] = sort(DRREX);


    for iCond = CondIComp(1,2:end)
        nexttile;

        KLDEyeEnd = GroupData.klDivgEyeEndSpd.klDivgEyeEndAve(iCond,KLDX_Slct_idx);
        AngErrAveY = GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllAve(iCond,idx);
        
        hold on
        % % plot the average result
        scatter(KLDEyeEnd,AngErrAveY,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(KLDEyeEnd,AngErrAveY,[0 0.1],[deg2rad(10),deg2rad(15)]);
        DRRE_KLD_LReg_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('KLD')
            ylabel('DRRE, Eye')
        end
        xlim([-0.2 0.2]); 
        ylim(ylimAngErrdeMeanCen); yticks(deg2rad(-30:15:30)); yticklabels(-30:15:30)
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        hold off

    end
    % GroupData.DRRE_KLD_LReg_Stat_Ave_Stat.DRRE_KLD_LReg_Stat_Ave = DRRE_KLD_LReg_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 1.5, Linear regression between Amp Err and KLD
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = 'AngErr_Targ_Sacc_LReg_Comb_DeSta_Cen';

    % % first downsample the KLD
    % KLDX = rad2deg(GroupData.klDivgEyeEndVel.vfPDFSamples);
    % DRREX = rad2deg(GroupData.AngErrEyeSpdBootSDeStaCen.SampXAveAveAllAve(2,:));
    % KLDX_Slct_idx = zeros(size(DRREX));
    % for i = 1:length(DRREX)
    %     [~,KLDX_Slct_idx(i)] = min(abs(KLDX - DRREX(i)));
    % end

    ARREX = GroupData.AmpErrEyeSpdBootSDeStaCen.SampXAveAveAllAve(2,:);
    ARREX = wrapTo2Pi(ARREX + pi/2);
    [ARREX,idx] = sort(ARREX);

    for iCond = CondIComp(1,2:end)
        nexttile;

        KLDEyeEnd = GroupData.klDivgEyeEndSpd.klDivgEyeEndAve(iCond,KLDX_Slct_idx);
        AmpErrAveY = GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllAve(iCond,idx);
        
        hold on
        % % plot the average result
        scatter(KLDEyeEnd,AmpErrAveY,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(KLDEyeEnd,AmpErrAveY,[0 0.1],[deg2rad(10),deg2rad(15)]);
        ARRE_KLD_LReg_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('KLD')
            ylabel('DRRE, Eye')
        end
        xlim([-0.2 0.2]); 
        ylim(ylimAmpErrdeMeanCen); 
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        hold off

    end
    GroupData.ARRE_KLD_LReg_Stat_Ave_Stat.ARRE_KLD_LReg_Stat_Ave = ARRE_KLD_LReg_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 2, Linear regression between Ang Err and RT, CCW and CW, deSta, Cen
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = 'AngErr_RT_LReg_DeSta_Cen';

    for iCond = CondI(2:end)
        subplot(2,3,iCond-1);

        AngErrAllSubjY = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        RTAllSubjY = GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        RTAveY = GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);
        
        hold on
        % Do the linear regression between Amp and Ang Err per each subj
        for iSubj = 1:SubjSize
            scatter(RTAllSubjY(iSubj,:),AngErrAllSubjY(iSubj,:),'Marker',MarkType{iSubj},...
                'MarkerEdgeColor',colorRGB1(iCond,:),'LineWidth',0.7,'MarkerEdgeAlpha',0.8);
            [StatResult,~] = F_FitLinearR_notxt(RTAllSubjY(iSubj,:),AngErrAllSubjY(iSubj,:));
            RTAngErrLReg_Stat_AllSubj(iSubj) = StatResult;
        end

        % plot the average result
        scatter(RTAveY,AmpErrAveY,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(RTAveY,AmpErrAveY,[70, 80],[deg2rad(10),deg2rad(15)]);
        RTAngErrLReg_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('RT, DeSta, Cen')
            ylabel('Ang Err, DeSta, Cen')
        end
        xlim(ylimRTdeMeanCen);
        ylim(ylimAngErrdeMeanCen); yticks(deg2rad(-30:15:30)); yticklabels(-30:15:30)
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        hold off
    end
    GroupData.RTAngErrLReg_Stat.RTAngErrLReg_Stat_AllSubj = RTAngErrLReg_Stat_AllSubj;
    GroupData.RTAngErrLReg_Stat.RTAngErrLReg_Stat_Ave = RTAngErrLReg_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 3, Linear regression between Ang Err and RT, Comb, deSta, Cen
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = 'AngErr_RT_LReg_DeSta_Cen_Comb';

    for iCond = CondIComp(1,2:end)
        nexttile;

        AngErrAllSubjY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        RTAllSubjY = GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        RTAveY = GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);
        
        hold on
        % Do the linear regression between Amp and Ang Err per each subj
        for iSubj = 1:SubjSize
            scatter(RTAllSubjY(iSubj,:),AngErrAllSubjY(iSubj,:),'Marker',MarkType{iSubj},...
                'MarkerEdgeColor',colorRGB1(iCond,:),'LineWidth',0.7,'MarkerEdgeAlpha',0.8);
            [StatResult,~] = F_FitLinearR_notxt(RTAllSubjY(iSubj,:),AngErrAllSubjY(iSubj,:));
            RTAngErrLReg_Stat_AllSubj(iSubj) = StatResult;
        end

        % plot the average result
        scatter(RTAveY,AmpErrAveY,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(RTAveY,AmpErrAveY,[70, 80],[deg2rad(10),deg2rad(15)]);
        RTAngErrLReg_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('RT, DeSta, Cen, Comb')
            ylabel('Ang Err, DeSta, Cen, Comb')
        end
        xlim(ylimRTdeMeanCen);
        ylim(ylimAngErrdeMeanCen); yticks(deg2rad(-30:15:30)); yticklabels(-30:15:30)
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        hold off
    end
    GroupData.RTAngErrLReg_Stat_Comb.RTAngErrLReg_Stat_AllSubj = RTAngErrLReg_Stat_AllSubj;
    GroupData.RTAngErrLReg_Stat_Comb.RTAngErrLReg_Stat_Ave = RTAngErrLReg_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4, Linear regression between Amp Err and RT, CCW and CW, deSta, Cen
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = 'AmpErr_RT_LReg_DeSta_Cen';

    for iCond = CondI(2:end)
        subplot(2,3,iCond-1);

        AmpErrAllSubjY = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        RTAllSubjY = GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        RTAveY = GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);
        
        hold on
        % Do the linear regression between Amp and Ang Err per each subj
        for iSubj = 1:SubjSize
            scatter(RTAllSubjY(iSubj,:),AmpErrAllSubjY(iSubj,:),'Marker',MarkType{iSubj},...
                'MarkerEdgeColor',colorRGB1(iCond,:),'LineWidth',0.7,'MarkerEdgeAlpha',0.8);
            [StatResult,~] = F_FitLinearR_notxt(RTAllSubjY(iSubj,:),AmpErrAllSubjY(iSubj,:));
            RTAmpErrLReg_Stat_AllSubj(iSubj) = StatResult;
        end

        % plot the average result
        scatter(RTAveY,AmpErrAveY,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(RTAveY,AmpErrAveY,[70, 80], [1.5 1.8]);
        RTAmpErrLReg_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('RT, DeSta, Cen')
            ylabel('Amp Err, DeSta, Cen')
        end
        xlim(ylimRTdeMeanCen);
        ylim(ylimAmpErrdeMeanCen); 
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        hold off
    end
    GroupData.RTAmpErrLReg_Stat.RTAmpErrLReg_Stat_AllSubj = RTAmpErrLReg_Stat_AllSubj;
    GroupData.RTAmpErrLReg_Stat.RTAmpErrLReg_Stat_Ave = RTAmpErrLReg_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5, Linear regression between Amp Err and RT, Comb, deSta, Cen
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = 'AmpErr_RT_LReg_DeSta_Cen_Comb';

    for iCond = CondIComp(1,2:end)
        nexttile;

        AmpErrAllSubjY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        RTAllSubjY = GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        RTAveY = GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);
        
        hold on
        % Do the linear regression between Amp and Ang Err per each subj
        for iSubj = 1:SubjSize
            scatter(RTAllSubjY(iSubj,:),AmpErrAllSubjY(iSubj,:),'Marker',MarkType{iSubj},...
                'MarkerEdgeColor',colorRGB1(iCond,:),'LineWidth',0.7,'MarkerEdgeAlpha',0.8);
            [StatResult,~] = F_FitLinearR_notxt(RTAllSubjY(iSubj,:),AmpErrAllSubjY(iSubj,:));
            RTAmpErrLReg_Stat_AllSubj(iSubj) = StatResult;
        end

        % plot the average result
        scatter(RTAveY,AmpErrAveY,'MarkerFaceColor',colorRGB2(iCond,:),'MarkerEdgeColor','none');
        [StatResult,~] = F_FitLinearR_txt(RTAveY,AmpErrAveY,[70, 80],[1.5 1.8]);
        RTAmpErrLReg_Stat_Ave = StatResult;

        if iCond == 2
            xlabel('RT, DeSta, Cen, Comb')
            ylabel('Amp Err, DeSta, Cen, Comb')
        end
        xlim(ylimRTdeMeanCen);
        ylim(ylimAmpErrdeMeanCen);
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        hold off
    end
    GroupData.RTAmpErrLReg_Stat_Comb.RTAmpErrLReg_Stat_AllSubj = RTAmpErrLReg_Stat_AllSubj;
    GroupData.RTAmpErrLReg_Stat_Comb.RTAmpErrLReg_Stat_Ave = RTAmpErrLReg_Stat_Ave;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 6, Cross correlation, Amp Err and Ang Err, DeSta, DeMean, Comb
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = 'AngErr_AmpErr_XCorr_Comb_DeSta_Cen';

    TargLocX = GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllAve(iCond,1:end-1);
    [~,I] = sort(TargLocX);
    TargLocXSort = TargLocX(I);

    % lagsX
    lagsX = cumsum(TargLocXSort(2:end) - TargLocXSort(1:end-1));
    lagsX = [-fliplr(lagsX),0,lagsX];
    r_xcorr = zeros(length(CondIComp(1,2:end)),length(lagsX));

    for iCond = CondIComp(1,2:end)
        subplot(2,3,iCond-1);

        AmpErrAllSubjY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);       
        AmpErrAveY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        AngErrAllSubjY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        % Do the linear regression between Amp and Ang Err per each subj
        % plot amp err on left and ang err on right
        yyaxis left
        set(gca, 'LineStyleOrder','-')
        yyaxis right
        set(gca, 'LineStyleOrder','--')
        hold on
        for iSubj = 1:SubjSize
            yyaxis left
            a = plot(TargLocX(I),AmpErrAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1);
            yyaxis right
            b = plot(TargLocX(I),AngErrAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','--','LineWidth',1);
        end
        % plot the average result
        yyaxis left
        plot(TargLocX(I),AmpErrAveY(I),'color',colorRGB(iCond,:),'LineStyle','-','LineWidth',2)
        ylim(ylimAmpErrdeMeanCenComp);
        yyaxis right
        plot(TargLocX(I),AmpErrAveY(I),'color',colorRGB(iCond,:),'LineStyle','--','LineWidth',2)
        ylim(ylimAngErrdeMeanCenComp); yticks(deg2rad(-30:30:60)); yticklabels(-30:30:60)
        hold off
        if iCond == 2
            xlabel('Targ Dir')
            yyaxis left
            ylabel('Amp Err, DeSta, Cen, Comb')
            yyaxis right
            ylabel('Ang Err, DeSta, Cen, Comb')
        end
        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        xline([pi/2,pi,3*pi/2],'LineWidth',1.5,'LineStyle',':');

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        % plot the xcorr result
        subplot(2,3,iCond+2);
        [c,lags] = xcorr(AmpErrAveY(I), AmpErrAveY(I), 'normalized');
        stem(lagsX,c,'color',colorRGB(iCond,:))
        xticks(deg2rad(-360:90:360))
        xticklabels(-360:90:360)
        ylim([-1,1])
        xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
        if iCond == 4
            xlabel('Phase Shift')
            ylabel('r-value')
        end
        set(gca,'FontSize',17)

        r_xcorr(iCond-1,:) = c;
        
    end
    GroupData.AngErrAmpErrLReg_Stat.r_xcorr = r_xcorr;
    GroupData.AngErrAmpErrLReg_Stat.lagsX = lagsX;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 7, XCorr between Ang Err and RT, CCW and CW, deSta, Cen
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    % iFigAcc = iFigAcc+1;
    % figure(iFigAcc)
    % set(gcf,'Position',[31,228,1486,712]);
    SaveName = 'AngErr_RT_XCorr_DeSta_Cen';

    for iDir = 1:2
        iFigAcc = iFigAcc+1;
        figure(iFigAcc)
        set(gcf,'Position',[31,228,1486,712]);
        iCondi = 0;
        for iCond = CondIComp(iDir,2:end)
            iCondi = iCondi+1;
            subplot(2,3,iCondi);

            AngErrAllSubjY = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
            AmpErrAveY = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

            RTAllSubjY = GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
            RTAveY = GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

            % Do the linear regression between Amp and Ang Err per each subj
            % plot amp err on left and ang err on right
            yyaxis left
            set(gca, 'LineStyleOrder','-')
            yyaxis right
            set(gca, 'LineStyleOrder','--')
            hold on
            for iSubj = 1:SubjSize
                yyaxis left
                a = plot(TargLocX(I),AngErrAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1);
                yyaxis right
                b = plot(TargLocX(I),RTAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','--','LineWidth',1);
            end
            % plot the average result
            yyaxis left
            plot(TargLocX(I),AmpErrAveY(I),'color',colorRGB(iCond,:),'LineStyle','-','LineWidth',2)
            ylim(ylimAngErrdeMeanCenComp); yticks(deg2rad(-30:30:60)); yticklabels(-30:30:60)
            yyaxis right
            plot(TargLocX(I),RTAveY(I),'color',colorRGB(iCond,:),'LineStyle','--','LineWidth',2)
            ylim(ylimRTdeMeanCenComp);
            hold off
            if iCond == 2
                xlabel('Targ Dir')
                yyaxis left
                ylabel('Ang Err, DeSta, Cen, Comb')
                yyaxis right
                ylabel('RT, DeSta, Cen, Comb')
            end
            xticks(deg2rad([0,90,180,270,360]))
            xticklabels([90,180,270,0,90])
            xlim(deg2rad([-5,365]))
            xline([pi/2,pi,3*pi/2],'LineWidth',1.5,'LineStyle',':');

            title(LegText{iCond},'FontWeight','normal')
            set(gca,'FontSize',17)

            % plot the xcorr result
            subplot(2,3,iCondi+3);
            [c,lags] = xcorr(AmpErrAveY(I), RTAveY(I), 'normalized');
            stem(lagsX,c,'color',colorRGB(iCond,:))
            xticks(deg2rad(-360:90:360))
            xticklabels(-360:90:360)
            ylim([-1,1])
            xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
            if iCond == 4
                xlabel('Phase Shift')
                ylabel('r-value')
            end
            set(gca,'FontSize',17)

            r_xcorr(iCond-1,:) = c;
        end
    end
    GroupData.RTAngErrLReg_Stat.r_xcorr = r_xcorr;
    GroupData.RTAngErrLReg_Stat.lagsX = lagsX;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 8, Cross correlation, Amp Err and Ang Err, DeSta, DeMean, Comb
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = 'AngErr_RT_XCorr_DeSta_Cen_Comb';

    for iCond = CondIComp(1,2:end)
        subplot(2,3,iCond-1);

        AngErrAllSubjY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        RTAllSubjY = GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        RTAveY = GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        % Do the linear regression between Amp and Ang Err per each subj
        % plot amp err on left and ang err on right
        yyaxis left
        set(gca, 'LineStyleOrder','-')
        yyaxis right
        set(gca, 'LineStyleOrder','--')
        hold on
        for iSubj = 1:SubjSize
            yyaxis left
            a = plot(TargLocX(I),AngErrAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1);
            yyaxis right
            b = plot(TargLocX(I),RTAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','--','LineWidth',1);
        end
        % plot the average result
        yyaxis left
        plot(TargLocX(I),AmpErrAveY(I),'color',colorRGB(iCond,:),'LineStyle','-','LineWidth',2)
        ylim(ylimAngErrdeMeanCenComp); yticks(deg2rad(-30:30:60)); yticklabels(-30:30:60)
        yyaxis right
        plot(TargLocX(I),RTAveY(I),'color',colorRGB(iCond,:),'LineStyle','--','LineWidth',2)
        ylim(ylimRTdeMeanCenComp);
        hold off

        if iCond == 2
            xlabel('Targ Dir')
            yyaxis left
            ylabel('Ang Err, DeSta, Cen, Comb')
            yyaxis right
            ylabel('RT, DeSta, Cen, Comb')
        end
        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        xline([pi/2,pi,3*pi/2],'LineWidth',1.5,'LineStyle',':');

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        % plot the xcorr result
        subplot(2,3,iCond+2);
        [c,lags] = xcorr(RTAveY(I), AmpErrAveY(I), 'normalized');
        stem(lagsX,c,'color',colorRGB(iCond,:))
        xticks(deg2rad(-360:90:360))
        xticklabels(-360:90:360)
        ylim([-1,1])
        xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
        if iCond == 4
            xlabel('Phase Shift')
            ylabel('r-value')
        end
        set(gca,'FontSize',17)

        r_xcorr(iCond-1,:) = c;
        
    end
    GroupData.RTAngErrLReg_Stat.r_xcorr_Comb = r_xcorr;
    GroupData.RTAngErrLReg_Stat.lagsX_Comb = lagsX;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end


%% 9, XCorr between Ang Err and RT, CCW and CW, deSta, Cen
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    % iFigAcc = iFigAcc+1;
    % figure(iFigAcc)
    % set(gcf,'Position',[31,228,1486,712]);
    SaveName = 'AmpErr_RT_XCorr_DeSta_Cen';

    for iDir = 1:2
        iFigAcc = iFigAcc+1;
        figure(iFigAcc)
        set(gcf,'Position',[31,228,1486,712]);
        iCondi = 0;
        for iCond = CondIComp(iDir,2:end)
            iCondi = iCondi+1;
            subplot(2,3,iCondi);

            AmpErrAllSubjY = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
            AmpErrAveY = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

            RTAllSubjY = GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
            RTAveY = GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

            % Do the linear regression between Amp and Ang Err per each subj
            % plot amp err on left and ang err on right
            yyaxis left
            set(gca, 'LineStyleOrder','-')
            yyaxis right
            set(gca, 'LineStyleOrder','--')
            hold on
            for iSubj = 1:SubjSize
                yyaxis left
                a = plot(TargLocX(I),AmpErrAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1);
                yyaxis right
                b = plot(TargLocX(I),RTAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','--','LineWidth',1);
            end
            % plot the average result
            yyaxis left
            plot(TargLocX(I),AmpErrAveY(I),'color',colorRGB(iCond,:),'LineStyle','-','LineWidth',2)
            ylim([-2,4]);
            yyaxis right
            plot(TargLocX(I),RTAveY(I),'color',colorRGB(iCond,:),'LineStyle','--','LineWidth',2)
            ylim(ylimRTdeMeanCenComp);
            hold off
            if iCond == 2
                xlabel('Targ Dir')
                yyaxis left
                ylabel('Amp Err, DeSta, Cen, Comb')
                yyaxis right
                ylabel('RT, DeSta, Cen, Comb')
            end
            xticks(deg2rad([0,90,180,270,360]))
            xticklabels([90,180,270,0,90])
            xlim(deg2rad([-5,365]))
            xline([pi/2,pi,3*pi/2],'LineWidth',1.5,'LineStyle',':');

            title(LegText{iCond},'FontWeight','normal')
            set(gca,'FontSize',17)

            % plot the xcorr result
            subplot(2,3,iCondi+3);
            [c,lags] = xcorr(AmpErrAveY(I), RTAveY(I), 'normalized');
            stem(lagsX,c,'color',colorRGB(iCond,:))
            xticks(deg2rad(-360:90:360))
            xticklabels(-360:90:360)
            ylim([-1,1])
            xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
            if iCond == 4
                xlabel('Phase Shift')
                ylabel('r-value')
            end
            set(gca,'FontSize',17)

            r_xcorr(iCond-1,:) = c;
        end
    end
    GroupData.RTAmpErrLReg_Stat.r_xcorr = r_xcorr;
    GroupData.RTAmpErrLReg_Stat.lagsX = lagsX;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 10, Cross correlation, Amp Err and Ang Err, DeSta, DeMean, Comb
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = 'AmpErr_RT_XCorr_DeSta_Cen_Comb';

    for iCond = CondIComp(1,2:end)
        subplot(2,3,iCond-1);

        AmpErrAllSubjY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        AmpErrAveY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        RTAllSubjY = GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllCondi{iCond}(:,1:end-1);
        RTAveY = GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,1:end-1);

        % Do the linear regression between Amp and Ang Err per each subj
        % plot amp err on left and ang err on right
        yyaxis left
        set(gca, 'LineStyleOrder','-')
        yyaxis right
        set(gca, 'LineStyleOrder','--')
        hold on
        for iSubj = 1:SubjSize
            yyaxis left
            a = plot(TargLocX(I),AmpErrAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1);
            yyaxis right
            b = plot(TargLocX(I),RTAllSubjY(iSubj,I),'color',colorRGB1(iCond,:),'LineStyle','--','LineWidth',1);
        end
        % plot the average result
        yyaxis left
        plot(TargLocX(I),AmpErrAveY(I),'color',colorRGB(iCond,:),'LineStyle','-','LineWidth',2)
        ylim([-2,4]);
        yyaxis right
        plot(TargLocX(I),RTAveY(I),'color',colorRGB(iCond,:),'LineStyle','--','LineWidth',2)
        ylim(ylimRTdeMeanCenComp);
        hold off

        if iCond == 2
            xlabel('Targ Dir')
            yyaxis left
            ylabel('Amp Err, DeSta, Cen, Comb')
            yyaxis right
            ylabel('RT, DeSta, Cen, Comb')
        end
        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        xline([pi/2,pi,3*pi/2],'LineWidth',1.5,'LineStyle',':');

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        
        % plot the xcorr result
        subplot(2,3,iCond+2);
        [c,lags] = xcorr(RTAveY(I), AmpErrAveY(I), 'normalized');
        stem(lagsX,c,'color',colorRGB(iCond,:))
        xticks(deg2rad(-360:90:360))
        xticklabels(-360:90:360)
        ylim([-1,1])
        xline(deg2rad(-360:90:360),'LineWidth',1,'LineStyle',':');
        if iCond == 4
            xlabel('Phase Shift')
            ylabel('r-value')
        end
        set(gca,'FontSize',17)

        r_xcorr(iCond-1,:) = c;
        
    end
    GroupData.RTAmpErrLReg_Stat.r_xcorr_Comb = r_xcorr;
    GroupData.RTAmpErrLReg_Stat.lagsX_Comb = lagsX;

%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 11, RT Sta to Mov, Eye direction, No de-Sta, Test diff stats methods:
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'RT_Targ_2E_XY_Mov2Sta';
    sigbarY = [265 270 275];

    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,7); 
    SampYAveAveAllCondi = cell(1,7);
    ShuffYAveAveAllCondi = cell(1,7);
    pVals = cell(1,7); seeds = cell(1,7);
    ReTime = 1000;
    for iCond = CondI
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
        for iSubj = 1:SubjSize
            RTEyeVelBootS = DataAll1(iSubj).sbd.RTEyeVelBootS;
            RTEyeVelShuff = DataAll1(iSubj).sbd.RTEyeVelShuff;

            % load the bootstrap result
            SampXAveAve = RTEyeVelBootS(iCond).SampXAveAve(:,1:end-1);
            SampYAveAve = RTEyeVelBootS(iCond).SampYAveAve(:,1:end-1);
            % load the shuff result for the future comparision
            ShuffYAveAve = RTEyeVelShuff(iCond).ShuffYAveAve(:,1:end-1);

            % sort the result
            [SampXAveAve, I] = sort(SampXAveAve);
            SampYAveAve = SampYAveAve(I);
            ShuffYAveAve = ShuffYAveAve(I);

            % combine the result
            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
            ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];
        end

        SampXAveAveAllCondi{iCond} = SampXAveAveAll;
        SampYAveAveAllCondi{iCond} = SampYAveAveAll;
        ShuffYAveAveAllCondi{iCond} = ShuffYAveAveAll;
        % plot all subject's data
        SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
        SampYAveAveAllAve(iCond,:) = mean(SampYAveAveAll,'omitmissing');
        SampYAveAveAllStd(iCond,:) = std(SampYAveAveAll,'omitmissing');
        SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        ShuffYAveAveAllAve(iCond,:) = mean(ShuffYAveAveAll,'omitmissing');
        ShuffYAveAveAllStd(iCond,:) = std(ShuffYAveAveAll,'omitmissing');
        ShuffYAveAveAllSE(iCond,:) = ShuffYAveAveAllStd(iCond,:)/sqrt(SubjSize);
    end
    % % save the data
    % GroupData.RTEyeVelDir.SampXAveAveAllCondi = SampXAveAveAllCondi;
    % GroupData.RTEyeVelDir.SampYAveAveAllCondi = SampYAveAveAllCondi;
    % GroupData.RTEyeVelDir.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    % GroupData.RTEyeVelDir.SampXAveAveAllAve = SampXAveAveAllAve;
    % GroupData.RTEyeVelDir.SampYAveAveAllAve = SampYAveAveAllAve;
    % GroupData.RTEyeVelDir.SampYAveAveAllStd = SampYAveAveAllStd;
    % GroupData.RTEyeVelDir.SampYAveAveAllSE = SampYAveAveAllSE;
    % GroupData.RTEyeVelDir.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    % GroupData.RTEyeVelDir.ShuffYAveAveAllStd = ShuffYAveAveAllStd;
    % GroupData.RTEyeVelDir.ShuffYAveAveAllSE = ShuffYAveAveAllSE;

    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = -1;
        hl = [];
        hold on
        for iCond = CondIComp(iDir,1:end)
            % use boundedline to plot which can also skip the nan point
            [hl{iCond},hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
            set(hl{iCond},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
            set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')
            iCondi = iCondi+1;
            
            if iCond ~=1
                % % change the statistic calculation into compare to stationary condition
                % [pVals{iCond}, seeds{iCond}] = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}, SampYAveAveAllCondi{1},...
                %     SampYAveAveAllAve(iCond,:), SampYAveAveAllAve(1,:), ReTime);
                % % pVals{iCond} = F_BootSStat_TwoSamp_pV8_pCorr(SampYAveAveAllCondi{iCond}, SampYAveAveAllCondi{1});
                % pVals{iCond} = mafdr(pVals{iCond},'BHFDR','true');
                % iCondi = iCondi+1;
                % F_CartPlotSigBar(SampXAveAveAllAve(iCond,:), pVals{iCond}, 0.05, sigbarY(iCondi));
                % % Correct pVals based on Bonf
                % % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05/41, sigbarY(iCondi));
                [clusters, p_values, ~, ~ ] = permutest(SampYAveAveAllCondi{iCond}', SampYAveAveAllCondi{1}',...
                    'true', 0.05, 1000, 'true');
                F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, sigbarY(iCondi));
                GroupData.RTEyeVelDir.pVals_2Shuff_Perm{iCond} = p_values;
                GroupData.RTEyeVelDir.pVals_2Shuff_Perm_Clust{iCond} = clusters;
            end
        end

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        xlim(deg2rad([-5,365]))
        ylim([150,300])
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        yline(sigbarY,'LineWidth',1,'LineStyle',':');
        hold off

        if iDir == 1
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('RT, ms')
            legend([hl{1},hl{2},hl{3},hl{4}],SpdName,'FontSize',17,'Box','off','Location','southeast')
        end
        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',17)

        

    end
    % GroupData.RTEyeVelDir.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.RTEyeVelDir.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.RTEyeVelDir.pVals_2Shuff_Boots = pVals;
    % GroupData.RTEyeVelDir.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.RTEyeVelDir.pVals_2Shuff_ttest_BHfdr = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 12, Cur Sta to Mov, Eye direction, No de-Sta, Test diff stats methods:
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'Cur_Eye_2E_XY_Mov2Sta';
    sigbarY = [0.13+0.01, 0.13+0.02, 0.13+0.03];
    
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,7);
    SampYAveAveAllCondi = cell(1,7);
    ShuffYAveAveAllCondi = cell(1,7);
    pVals = cell(1,7);
    ReTime = 1000;
    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = -1;
        hl = [];
        hold on
        for iCond = CondIComp(iDir,1:end)
            iCondi = iCondi+1;
            SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
            for iSubj = 1:SubjSize
                CurEyeVelBootS = DataAll1(iSubj).sbd.CurEyeVelBootS;
                CurEyeVelShuff = DataAll1(iSubj).sbd.CurEyeVelShuff;
    
                % load the bootstrap result
                SampXAveAve = CurEyeVelBootS(iCond).SampXAveAve(:,1:end-1);
                SampYAveAve = CurEyeVelBootS(iCond).SampYAveAve(:,1:end-1);
                % load the shuff result for the future comparision
                ShuffYAveAve = CurEyeVelShuff(iCond).ShuffYAveAve(:,1:end-1);
                
                % sort the result
                [SampXAveAve, I] = sort(SampXAveAve);
                SampYAveAve = SampYAveAve(I);
                ShuffYAveAve = ShuffYAveAve(I);
                
                % combine the result
                SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
                SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
                ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];
            end
    
            SampXAveAveAllCondi{iCond} = SampXAveAveAll;
            SampYAveAveAllCondi{iCond} = SampYAveAveAll;
            ShuffYAveAveAllCondi{iCond} = ShuffYAveAveAll;
            % plot all subject's data
            SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
            SampYAveAveAllAve(iCond,:) = mean(SampYAveAveAll,'omitmissing');
            SampYAveAveAllStd(iCond,:) = std(SampYAveAveAll,'omitmissing');
            SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
            ShuffYAveAveAllAve(iCond,:) = mean(ShuffYAveAveAll,'omitmissing');

            % % save the data
            % GroupData.CurEyeVelDir.SampXAveAveAllCondi = SampXAveAveAllCondi;
            % GroupData.CurEyeVelDir.SampYAveAveAllCondi = SampYAveAveAllCondi;
            % GroupData.CurEyeVelDir.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
            % GroupData.CurEyeVelDir.SampXAveAveAllAve = SampXAveAveAllAve;
            % GroupData.CurEyeVelDir.SampYAveAveAllAve = SampYAveAveAllAve;
            % GroupData.CurEyeVelDir.SampYAveAveAllStd = SampYAveAveAllStd;
            % GroupData.CurEyeVelDir.SampYAveAveAllSE = SampYAveAveAllSE;
            % GroupData.CurEyeVelDir.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
            % GroupData.CurEyeVelDir.ShuffYAveAveAllStd = ShuffYAveAveAllStd;
            % GroupData.CurEyeVelDir.ShuffYAveAveAllSE = ShuffYAveAveAllSE;
    
            % use boundedline to plot which can also skip the nan point
            [hl{iCond},hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
            set(hl{iCond},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
            set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')
    
            if iCond ~=1
                % % change the statistic calculation into compare to stationary condition
                % % [pVals{iCond}, seeds{iCond}] = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}, SampYAveAveAllCondi{1},...
                % %     SampYAveAveAllAve(iCond,:), SampYAveAveAllAve(1,:), ReTime);
                % pVals{iCond} = F_BootSStat_TwoSamp_pV8_pCorr(SampYAveAveAllCondi{iCond}, SampYAveAveAllCondi{1});
                % pVals{iCond} = mafdr(pVals{iCond},'BHFDR','true');
                % iCondi = iCondi+1;
                % F_CartPlotSigBar(SampXAveAveAllAve(iCond,:), pVals{iCond}, 0.05, sigbarY(iCondi));
                % % Correct pVals based on Bonf
                % % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05/41, sigbarY(iCondi));
                % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
                [clusters, p_values, ~, ~ ] = permutest(SampYAveAveAllCondi{iCond}', SampYAveAveAllCondi{1}',...
                    'true', 0.05, 1000, 'true');
                F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, sigbarY(iCondi));
                GroupData.CurEyeVelDir.pVals_2Shuff_Perm{iCond} = p_values;
                GroupData.CurEyeVelDir.pVals_2Shuff_Perm_Clust{iCond} = clusters;
            end
            
        end
    
        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-pi/12, pi/12])
        yticks([-pi/12, -pi/18, -pi/36, 0, pi/36, pi/18, pi/12])
        yticklabels(rad2deg([-pi/12, -pi/18, -pi/36, 0, pi/36, pi/18, pi/12]))
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        yline(sigbarY,'LineWidth',1,'LineStyle',':');
        hold off
    
        if iDir == 1
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('Orginal Cur, deg')
            legend([hl{1},hl{2},hl{3},hl{4}],SpdName,'FontSize',17,'Box','off','Location','southeast')
        end
        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',17)

        
    end
    % GroupData.CurEyeVelDir.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.CurEyeVelDir.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.CurEyeVelDir.pVals_2Shuff_Boots = pVals;
    % GroupData.CurEyeVelDir.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.CurEyeVelDir.pVals_2Shuff_ttest_BHfdr = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 13. Do the function plots for bootstrap
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = '/BootStrap_Function'; % zero mean

    % sample subject 4
    SubjNo = 4;
    iCond = 4; % CCW 45°/s

    TarDir = DataAll1(SubjNo).sbd.TarDir;
    TrialStatus = DataAll1(SubjNo).sbd.TrialStatus;
    
    datas1 = find(TarDir == iCond & (TrialStatus == 1 | TrialStatus == 5));
    XV = mod(wrapTo2Pi(DataAll1(SubjNo).sbd.TarEnd2E(3,datas1))-pi/2,pi*2);
    YV = DataAll1(SubjNo).sbd.SacAmpErr1(datas1);
    
    SampNAll = DataAll1(SubjNo).sbd.AmpErrTargVelBootS(iCond).SampNAll;
    SampXAve = DataAll1(SubjNo).sbd.AmpErrTargVelBootS(iCond).SampXAve;
    SampYAve = DataAll1(SubjNo).sbd.AmpErrTargVelBootS(iCond).SampYAve;
    SampXAveAve = DataAll1(SubjNo).sbd.AmpErrTargVelBootS(iCond).SampXAveAve;
    SampYAveAve = DataAll1(SubjNo).sbd.AmpErrTargVelBootS(iCond).SampYAveAve;
    [~,I1] = sort(SampXAveAve);

    % plot the sample figure 1
    subplot(2,2,1)
    hold on
    scatter(XV,YV,'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');
    % mark and plot the first sampling
    a = scatter(XV(SampNAll(3,:)),YV(SampNAll(3,:)),100,'Marker','+','MarkerFaceColor','none','MarkerEdgeColor','b','LineWidth',1);
    legend(a,'1st Sampling','Box','off','AutoUpdate','off','FontSize',15)
    % plot the moving average
    plot(SampXAve(3,I1),SampYAve(3,I1),'b--','LineWidth',1.5);
    xline(pi/2,'LineWidth',1,'LineStyle',':');
    xline(pi,'LineWidth',1,'LineStyle',':');
    xline(3*pi/2,'LineWidth',1,'LineStyle',':');
    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))
    ylim([-5,5])
    xlabel('Targ Dir at Sac End, °')
    ylabel('Amp RRE, °')
    set(gca,'FontSize',15)
    hold off

    % plot the sample figure 2
    subplot(2,2,2)
    hold on
    scatter(XV,YV,'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');
    % mark and plot the first sampling
    a = scatter(XV(SampNAll(3,:)),YV(SampNAll(3,:)),100,'Marker','+','MarkerFaceColor','none','MarkerEdgeColor','b');
    b = scatter(XV(SampNAll(9,:)),YV(SampNAll(9,:)),70,'Marker','diamond','MarkerFaceColor','none','MarkerEdgeColor','g');
    legend([a,b],{'1st Sampling','2nd Sampling'},'Box','off','AutoUpdate','off','FontSize',15)
    % plot the moving average
    plot(SampXAve(3,I1),SampYAve(3,I1),'b--','LineWidth',1.5);
    plot(SampXAve(9,I1),SampYAve(9,I1),'g--','LineWidth',1.5);
    xline(pi/2,'LineWidth',1,'LineStyle',':');
    xline(pi,'LineWidth',1,'LineStyle',':');
    xline(3*pi/2,'LineWidth',1,'LineStyle',':');
    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))
    ylim([-5,5])
    set(gca,'FontSize',15)
    hold off

    % plot the sample figure 2
    subplot(2,2,3)
    hold on
    % plot the moving average for each sampling
    c = plot(SampXAve(:,I1)',SampYAve(:,I1)','LineStyle','--','LineWidth',0.5,'Color',[0.75 0.75 0.75]);
    scatter(XV,YV,'MarkerFaceColor',colorRGB(iCond,:),'MarkerEdgeColor','none');
    % plot the average across moving average
    d = plot(SampXAveAve(I1),SampYAveAve(I1),'k-','LineWidth',1.5);
    legend([c(1),d],{'1000 Samplings','1000 Samplings Ave'},'Box','off','AutoUpdate','off','FontSize',15)
    xline(pi/2,'LineWidth',1,'LineStyle',':');
    xline(pi,'LineWidth',1,'LineStyle',':');
    xline(3*pi/2,'LineWidth',1,'LineStyle',':');
    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))
    ylim([-5,5])
    hold off

    set(gca,'FontSize',15)

%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% How do I rmv the sta trend
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    % iFigAcc = iFigAcc+1;
    % figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = '/BootStrap_Function'; % zero mean

    % sample subject 4
    SubjNo = 4;
    iCond1 = 4; % CCW 30°/s
    % iCond1 = 7; % CW 30°/s
    iCond2 = 1; % Sta
    winSize = pi/6; % 30 deg

    TarDir = DataAll1(SubjNo).sbd.TarDir;
    TrialStatus = DataAll1(SubjNo).sbd.TrialStatus;
    
    datas1 = find(TarDir == iCond1 & (TrialStatus == 1 | TrialStatus == 5));
    XV1 = mod(wrapTo2Pi(DataAll1(SubjNo).sbd.TarEnd2E(3,datas1))-pi/2,pi*2);
    YV11 = DataAll1(SubjNo).sbd.SacAmpErr1(datas1); % raw amp error
    YV12 = DataAll1(SubjNo).sbd.SacAmpErr1DeStaT(datas1); % amp error rmv sta trend
    YV13 = DataAll1(SubjNo).sbd.SacAmpErr1DeStaTCen1(datas1); % amp error rmv sta trend

    datas2 = find(TarDir == iCond2 & (TrialStatus == 1 | TrialStatus == 5));
    XV2 = mod(wrapTo2Pi(DataAll1(SubjNo).sbd.TarEnd2E(3,datas2))-pi/2,pi*2);
    YV21 = DataAll1(SubjNo).sbd.SacAmpErr1(datas2); % raw amp error
    YV22 = DataAll1(SubjNo).sbd.SacAmpErr1DeStaT(datas2); % amp error rmv sta trend

    % plot the sample figure 1
    subplot(2,2,1)
    hold on
    a = scatter(XV1,YV11,'MarkerFaceColor',colorRGB1(iCond1,:),'MarkerEdgeColor','none');
    b = scatter(XV2,YV21,'MarkerFaceColor',colorRGB1(iCond2,:),'MarkerEdgeColor','none');
    legend([a,b],{'CCW 45°/s','Sta'},'Box','off','AutoUpdate','off','FontSize',15)
    % legend([a,b],{'CW 45°/s','Sta'},'Box','off','AutoUpdate','off','FontSize',15)
    % plot the moving average
    winSize = pi/6; % 30 deg 
    stepSize = winSize; winRange = [0,2*pi-winSize];
    XAve = []; YAve1 = []; YAve2 = [];
    for stWin = winRange(1):stepSize:winRange(2)
        edWin = stWin + winSize;
        XAve = [XAve, wrapTo2Pi(circ_mean([stWin,edWin]'))];
        % Find the indices of XV that fall within the current window
        XInd1 = XV1 >= stWin & XV1 < edWin;
        XInd2 = XV2 >= stWin & XV2 < edWin;
        YAve1 = [YAve1, mean(YV11(XInd1),'omitmissing')];
        YAve2 = [YAve2, mean(YV21(XInd2),'omitmissing')];
    end
    scatter(XAve,YAve1,100,'Marker','*','MarkerFaceColor','none','MarkerEdgeColor',colorRGB2(iCond1,:),'Linewidth',1.5);
    scatter(XAve,YAve2,100,'Marker','*','MarkerFaceColor','none','MarkerEdgeColor',colorRGB2(iCond2,:),'Linewidth',1.5);

    xline(0:winSize:2*pi-winSize,'LineWidth',1,'LineStyle','--');
    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))
    ylim([-5,5])
    xlabel('Targ Dir at Sac End, °')
    ylabel('Amp Error, °')
    set(gca,'FontSize',15)
    hold off

    % plot the sample figure 2
    subplot(2,2,2)
    hold on
    a = scatter(XV1,YV12,'MarkerFaceColor',colorRGB1(iCond1,:),'MarkerEdgeColor','none');
    b = scatter(XV2,YV22,'MarkerFaceColor',colorRGB1(iCond2,:),'MarkerEdgeColor','none');
    legend([a,b],{'CCW 45°/s','Sta'},'Box','off','AutoUpdate','off','FontSize',15)
    % legend([a,b],{'CW 45°/s','Sta'},'Box','off','AutoUpdate','off','FontSize',15)
    % plot the moving average
    winSize = pi/6; % 30 deg 
    stepSize = winSize; winRange = [0,2*pi-winSize];
    XAve = []; YAve1 = []; YAve2 = [];
    for stWin = winRange(1):stepSize:winRange(2)
        edWin = stWin + winSize;
        XAve = [XAve, wrapTo2Pi(circ_mean([stWin,edWin]'))];
        % Find the indices of XV that fall within the current window
        XInd1 = XV1 >= stWin & XV1 < edWin;
        XInd2 = XV2 >= stWin & XV2 < edWin;
        YAve1 = [YAve1, mean(YV12(XInd1),'omitmissing')];
        YAve2 = [YAve2, mean(YV22(XInd2),'omitmissing')];
    end
    scatter(XAve,YAve1,100,'Marker','*','MarkerFaceColor','none','MarkerEdgeColor',colorRGB2(iCond1,:),'Linewidth',1.5);
    scatter(XAve,YAve2,100,'Marker','*','MarkerFaceColor','none','MarkerEdgeColor',colorRGB2(iCond2,:),'Linewidth',1.5);
    
    YAve1Ave = mean(YV12,'omitmissing');
    xline(0:winSize:2*pi-winSize,'LineWidth',1,'LineStyle','--');
    yline(YAve1Ave,'LineWidth',1.5,'LineStyle','--','Color',colorRGB2(iCond1,:));
    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))
    ylim([-5,5])
    xlabel('Targ Dir at Sac End, °')
    ylabel('Amp Error rmv Sta, °')
    set(gca,'FontSize',15)
    hold off

    % plot the sample figure 3
    subplot(2,2,3)
    hold on
    a = scatter(XV1,YV13,'MarkerFaceColor',colorRGB1(iCond1,:),'MarkerEdgeColor','none');
    b = scatter(XV2,YV22,'MarkerFaceColor',colorRGB1(iCond2,:),'MarkerEdgeColor','none');
    legend([a,b],{'CCW 45°/s','Sta'},'Box','off','AutoUpdate','off','FontSize',15)
    % legend([a,b],{'CW 45°/s','Sta'},'Box','off','AutoUpdate','off','FontSize',15)
    % plot the moving average
    winSize = pi/6; % 30 deg 
    stepSize = winSize; winRange = [0,2*pi-winSize];
    XAve = []; YAve1 = []; YAve2 = [];
    for stWin = winRange(1):stepSize:winRange(2)
        edWin = stWin + winSize;
        XAve = [XAve, wrapTo2Pi(circ_mean([stWin,edWin]'))];
        % Find the indices of XV that fall within the current window
        XInd1 = XV1 >= stWin & XV1 < edWin;
        XInd2 = XV2 >= stWin & XV2 < edWin;
        YAve1 = [YAve1, mean(YV13(XInd1),'omitmissing')];
        YAve2 = [YAve2, mean(YV22(XInd2),'omitmissing')];
    end
    scatter(XAve,YAve1,100,'Marker','*','MarkerFaceColor','none','MarkerEdgeColor',colorRGB2(iCond1,:),'Linewidth',1.5);
    scatter(XAve,YAve2,100,'Marker','*','MarkerFaceColor','none','MarkerEdgeColor',colorRGB2(iCond2,:),'Linewidth',1.5);
    YAve1Ave = mean(YV13,'omitmissing');
    yline(YAve1Ave,'LineWidth',1.5,'LineStyle','--','Color',colorRGB2(iCond1,:));

    % add a moving average
    winSize = pi/4;
    stepSize = pi/20;
    winRange = [0,2*pi];
    [XAve, YAve, YStd] = F_CartScaSlidWin_PolData1(winSize,stepSize,XV1,YV13,winRange);
    % use boundedline to plot which can also skip the nan point
    [XAve,I] = sort(XAve); YAve = YAve(I); YStd = YStd(I);
    [hl1,hp] = boundedline(XAve,YAve,YStd);
    set(hl1,'color',colorRGB2(iCond1,:),'LineStyle','-','LineWidth',1.5);
    set(hp,'FaceColor',colorRGB1(iCond,:),'FaceAlpha',0,'EdgeColor','none')

    xline(0:winSize:2*pi-winSize,'LineWidth',1,'LineStyle','--');
    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))
    ylim([-5,5])
    xlabel('Targ Dir at Sac End, °')
    ylabel('Amp RRE rmv Sta, °')
    set(gca,'FontSize',15)
    hold off

    % plot the boostrap result on figure 4
    subplot(2,2,4)
    hold on
    SampNAll = DataAll1(SubjNo).sbd.AmpErrTargVelBootS_DeSta_Cen(iCond1).SampNAll;
    SampXAve = DataAll1(SubjNo).sbd.AmpErrTargVelBootS_DeSta_Cen(iCond1).SampXAve;
    SampYAve = DataAll1(SubjNo).sbd.AmpErrTargVelBootS_DeSta_Cen(iCond1).SampYAve;
    SampXAveAve = DataAll1(SubjNo).sbd.AmpErrTargVelBootS_DeSta_Cen(iCond1).SampXAveAve;
    SampYAveAve = DataAll1(SubjNo).sbd.AmpErrTargVelBootS_DeSta_Cen(iCond1).SampYAveAve;
    [~,I1] = sort(SampXAveAve);
    c = plot(SampXAve(:,I1)',SampYAve(:,I1)','LineStyle','--','LineWidth',0.5,'Color',[0.75 0.75 0.75]);
    a = scatter(XV1,YV13,'MarkerFaceColor',colorRGB1(iCond1,:),'MarkerEdgeColor','none');
    d = plot(SampXAveAve(I1),SampYAveAve(I1),'Color',colorRGB2(iCond1,:),'LineWidth',1.5);
    legend([c(1),d],{'1000 Samplings','1000 Samplings Ave'},'Box','off','AutoUpdate','off','FontSize',15)

    xline(0:winSize:2*pi-winSize,'LineWidth',1,'LineStyle','--');
    xticks(deg2rad([0,90,180,270,360]))
    xticklabels([90,180,270,0,90])
    xlim(deg2rad([-5,365]))
    ylim([-5,5])
    xlabel('Targ Dir at Sac End, °')
    ylabel('Amp RRE rmv Sta, °')
    set(gca,'FontSize',15)
    hold off


%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end
