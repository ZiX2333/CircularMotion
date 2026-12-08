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

%% 1. Curvature， Compare moving conditons to stationary, keep the stationary trend
% Save the each subject's combined results
SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
SampXAveAveAllCondi = cell(1,7);
SampYAveAveAllCondi = cell(1,7);
ShuffYAveAveAllCondi = cell(1,7);
for iCond = CondI
    SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
    for iSubj = 1:SubjSize
        CurEyeVelBootS = DataAll1(iSubj).sbd.CurEyeVelBootS;
        CurEyeVelShuff = DataAll1(iSubj).sbd.CurEyeVelShuff;

        % load the bootstrap result
        SampXAveAve = CurEyeVelBootS(iCond).SampXAveAve;
        SampYAveAve = CurEyeVelBootS(iCond).SampYAveAve;
        % load the shuff result for the future comparision
        ShuffYAveAve = CurEyeVelShuff(iCond).ShuffYAveAve;
        % combine the result
        SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
        SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
        ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

        % sort the result
        [SampXAveAve, I1] = sort(SampXAveAve);
        SampYAveAve = SampYAveAve(I1);
        ShuffYAveAve = ShuffYAveAve(I1);
    end
    SampXAveAveAllCondi{iCond} = SampXAveAveAll;
    SampYAveAveAllCondi{iCond} = SampYAveAveAll;
    ShuffYAveAveAllCondi{iCond} = ShuffYAveAveAll;
    % plot all subject's data
    SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
    SampYAveAveAllAve(iCond,:) = mean(SampYAveAveAll,'omitmissing');
    SampYAveAveAllStd(iCond,:) = std(SampYAveAveAll,'omitmissing');
    ShuffYAveAveAllAve(iCond,:) = mean(ShuffYAveAveAll,'omitmissing');
    SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
end

% plot the CCW compare with flipped CW results
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'Cur_Eye_2E_XY_CCW2FlipedCW';

    pVals = cell(1,4); 
    ReTime = 1000;
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hl = [];

        hold on
        % plot the CCW first
        [~, I1] = sort(SampXAveAveAllAve(iCond,:));
        % use boundedline to plot which can also skip the nan point
        [hl{1},hp] = boundedline(SampXAveAveAllAve(iCond,I1),SampYAveAveAllAve(iCond,I1),SampYAveAveAllSE(iCond,I1));
        set(hl{1},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % plot the flipped CW
        iCondii = CondIComp(2,iCond);
        SampX = 2*pi - SampXAveAveAllAve(iCondii,:);
        [~, I2] = sort(SampX);
        % use boundedline to plot which can also skip the nan point
        [hl{2},hp] = boundedline(SampX(I2),SampYAveAveAllAve(iCondii,I2),SampYAveAveAllSE(iCondii,I2));
        set(hl{2},'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % Statistic, CCW compare to flipped CW
        pVals{iCond} = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}(:,I1), SampYAveAveAllCondi{iCondii}(:,I2),...
            SampYAveAveAllAve(iCond,I1), SampYAveAveAllAve(iCondii,I2), ReTime);
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I1), pVals{iCond}, 0.05, 0.15);
        F_CartPlotSigBar(SampX(I2), pVals{iCond}, 0.05, 0.15);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-pi/18, pi/18])
        yticks([-pi/18, -pi/36, 0, pi/36, pi/18])
        yticklabels(rad2deg([-pi/18, -pi/36, 0, pi/36, pi/18]))
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        legend([hl{1},hl{2}],CondICompName,'FontSize',17,'Box','off','Location','southeast')

        if iCondi == 1
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('Orginal Cur, deg')
        end

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 2. RT， Compare CCW to CW, keep stationary trend
% Save the each subject's combined results
SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
SampXAveAveAllCondi = cell(1,7);
SampYAveAveAllCondi = cell(1,7);
ShuffYAveAveAllCondi = cell(1,7);
for iCond = CondI
    SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
    for iSubj = 1:SubjSize
        RTTargVelBootSDeSta = DataAll1(iSubj).sbd.RTTargVelBootS;
        RTTargVelShuffDeSta = DataAll1(iSubj).sbd.RTTargVelShuff;

        % load the bootstrap result
        SampXAveAve = RTTargVelBootSDeSta(iCond).SampXAveAve;
        SampYAveAve = RTTargVelBootSDeSta(iCond).SampYAveAve;
        % load the shuff result for the future comparision
        ShuffYAveAve = RTTargVelShuffDeSta(iCond).ShuffYAveAve;
        % combine the result
        SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
        SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
        ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

        % sort the result
        [SampXAveAve, I1] = sort(SampXAveAve);
        SampYAveAve = SampYAveAve(I1);
        ShuffYAveAve = ShuffYAveAve(I1);
    end
    SampXAveAveAllCondi{iCond} = SampXAveAveAll;
    SampYAveAveAllCondi{iCond} = SampYAveAveAll;
    ShuffYAveAveAllCondi{iCond} = ShuffYAveAveAll;
    % plot all subject's data
    SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
    SampYAveAveAllAve(iCond,:) = mean(SampYAveAveAll,'omitmissing');
    SampYAveAveAllStd(iCond,:) = std(SampYAveAveAll,'omitmissing');
    ShuffYAveAveAllAve(iCond,:) = mean(ShuffYAveAveAll,'omitmissing');
    SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
end

% plot the CCW compare with flipped CW results
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'RT_Targ_2E_XY_CCW2FlipedCW';

    pVals = cell(1,4); 
    ReTime = 1000;
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hl = [];

        hold on
        % plot the CCW first
        [~, I1] = sort(SampXAveAveAllAve(iCond,:));
        % use boundedline to plot which can also skip the nan point
        [hl{1},hp] = boundedline(SampXAveAveAllAve(iCond,I1),SampYAveAveAllAve(iCond,I1),SampYAveAveAllSE(iCond,I1));
        set(hl{1},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % plot the flipped CW
        iCondii = CondIComp(2,iCond);
        SampX = 2*pi - SampXAveAveAllAve(iCondii,:);
        [~, I2] = sort(SampX);
        % use boundedline to plot which can also skip the nan point
        [hl{2},hp] = boundedline(SampX(I2),SampYAveAveAllAve(iCondii,I2),SampYAveAveAllSE(iCondii,I2));
        set(hl{2},'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % Statistic, CCW compare to flipped CW
        pVals{iCond} = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}(:,I1), SampYAveAveAllCondi{iCondii}(:,I2),...
            SampYAveAveAllAve(iCond,I1), SampYAveAveAllAve(iCondii,I2), ReTime);
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I1), pVals{iCond}, 0.05, 0.15);
        F_CartPlotSigBar(SampX(I2), pVals{iCond}, 0.05, 280);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([180,300])
        % ylim([-200,200])
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        legend([hl{1},hl{2}],CondICompName,'FontSize',17,'Box','off','Location','southeast')

        if iCondi == 1
            xlabel('Targ Direction at Sacc End, deg')
            ylabel('Orginal RT (CW flipped), ms')
        end

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 3. RT, CCW to CW, rm stationary trend and centralized
% Save the each subject's combined results
SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
SampXAveAveAllCondi = cell(1,7);
SampYAveAveAllCondi = cell(1,7);
ShuffYAveAveAllCondi = cell(1,7);
for iCond = CondI
    SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
    for iSubj = 1:SubjSize
        RTTargVelBootS = DataAll1(iSubj).sbd.RTTargVelBootS_DeSta_Cen;
        RTTargVelShuff = DataAll1(iSubj).sbd.RTTargVelShuff_DeSta_Cen;

        % load the bootstrap result
        SampXAveAve = RTTargVelBootS(iCond).SampXAveAve;
        SampYAveAve = RTTargVelBootS(iCond).SampYAveAve;
        % load the shuff result for the future comparision
        ShuffYAveAve = RTTargVelShuff(iCond).ShuffYAveAve;
        % combine the result
        SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
        SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
        ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

        % sort the result
        [SampXAveAve, I1] = sort(SampXAveAve);
        SampYAveAve = SampYAveAve(I1);
        ShuffYAveAve = ShuffYAveAve(I1);
    end
    SampXAveAveAllCondi{iCond} = SampXAveAveAll;
    SampYAveAveAllCondi{iCond} = SampYAveAveAll;
    ShuffYAveAveAllCondi{iCond} = ShuffYAveAveAll;
    % plot all subject's data
    SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
    SampYAveAveAllAve(iCond,:) = mean(SampYAveAveAll,'omitmissing');
    SampYAveAveAllStd(iCond,:) = std(SampYAveAveAll,'omitmissing');
    ShuffYAveAveAllAve(iCond,:) = mean(ShuffYAveAveAll,'omitmissing');
    SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
end

% plot the CCW compare with flipped CW results
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'RT_Eye_DeSta_Cen_2E_XY_CCW2FlipedCW';

    pVals = cell(1,4); 
    ReTime = 1000;
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hl = [];

        hold on
        % plot the CCW first
        [~, I1] = sort(SampXAveAveAllAve(iCond,:));
        % use boundedline to plot which can also skip the nan point
        [hl{1},hp] = boundedline(SampXAveAveAllAve(iCond,I1),SampYAveAveAllAve(iCond,I1),SampYAveAveAllSE(iCond,I1));
        set(hl{1},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % plot the flipped CW
        iCondii = CondIComp(2,iCond);
        SampX = 2*pi - SampXAveAveAllAve(iCondii,:);
        [~, I2] = sort(SampX);
        % use boundedline to plot which can also skip the nan point
        [hl{2},hp] = boundedline(SampX(I2),SampYAveAveAllAve(iCondii,I2),SampYAveAveAllSE(iCondii,I2));
        set(hl{2},'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % Statistic, CCW compare to flipped CW
        pVals{iCond} = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}(:,I1), SampYAveAveAllCondi{iCondii}(:,I2),...
            SampYAveAveAllAve(iCond,I1), SampYAveAveAllAve(iCondii,I2), ReTime);
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I1), pVals{iCond}, 0.05, 0.15);
        F_CartPlotSigBar(SampX(I2), pVals{iCond}, 0.05, 45);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-50,50])
        % ylim([180,300])
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        legend([hl{1},hl{2}],CondICompName,'FontSize',17,'Box','off','Location','southeast')

        if iCondi == 1
            xlabel('Eye Direction at Sacc End, deg')
            % ylabel('Cen RT rm-Sta (CW flipped), ms')
            % ylabel('Cen RT rm-Sta, ms')
            ylabel('RT, ms')
        end

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end

    GroupData.RTTargVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    GroupData.RTTargVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    GroupData.RTTargVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    GroupData.RTTargVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    GroupData.RTTargVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    GroupData.RTTargVelBootSDeStaCen.pVals_flipCW2CCW = pVals;
    
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4. Amp Err, CCW to CW, rm stationary trend and centralized
% Save the each subject's combined results
% plot the CCW compare with flipped CW results
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'AmpErr_Targ_DeSta_Cen_2E_XY_CCW2FlipedCW';

    pVals = cell(1,4); 
    ReTime = 1000;
    iCondi = 0;
    
    SampXAveAveAllAve = GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllAve;
    SampYAveAveAllAve = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllAve;
    SampYAveAveAllStd = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllStd;
    SampYAveAveAllSE = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllSE;
    
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hl = [];

        p_values = GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW2flipCW_Perm{iCond};
        clusters = GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW2flipCW_Perm_Clust{iCond};

        hold on
        % plot the CCW first
        % use boundedline to plot which can also skip the nan point
        [hl{1},hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllSE(iCond,:));
        set(hl{1},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % plot the flipped CW
        iCondii = CondIComp(2,iCond);
        SampX = 2*pi - SampXAveAveAllAve(iCondii,:);
        [~, I2] = sort(SampX);
        % use boundedline to plot which can also skip the nan point
        [hl{2},hp] = boundedline(SampX(I2),SampYAveAveAllAve(iCondii,I2),SampYAveAveAllSE(iCondii,I2));
        set(hl{2},'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % % Statistic, CCW compare to flipped CW
        % pVals{iCond} = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}(:,I1), SampYAveAveAllCondi{iCondii}(:,I2),...
        %     SampYAveAveAllAve(iCond,I1), SampYAveAveAllAve(iCondii,I2), ReTime);
        % % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I1), pVals{iCond}, 0.05, 0.15);
        % F_CartPlotSigBar(SampX(I2), pVals{iCond}, 0.05, 1.8);

        % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        % [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondi{iCond}', SampYAveAveAllCondi{iCondii}(:,I2)',...
        %     'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, 1.5);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-2,2])
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        legend([hl{1},hl{2}],CondICompName,'FontSize',17,'Box','off','Location','southeast')

        if iCondi == 1
            xlabel('Targ Direction at Sacc End, deg')
            ylabel('Cen Amp Err rm-Sta (CW flipped), ms')
            % ylabel('Cen Amp Err rm-Sta, deg')
        end

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        % GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW2flipCW_Perm{iCond} = p_values;
        % GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW2flipCW_Perm_Clust{iCond} = clusters;
    end
    % GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    % GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    % GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_flipCW2CCW = pVals;

%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5. Ang Err, CCW to CW, rm stationary trend and centralized

% plot the CCW compare with flipped CW results
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'AngErr_Targ_DeSta_Cen_2E_XY_CCW2FlipedCW';

    SampXAveAveAllAve = GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllAve;
    SampYAveAveAllAve = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve;
    SampYAveAveAllStd = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllStd;
    SampYAveAveAllSE = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllSE;
    SampYAveAveAllCondi = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi;

    pVals = cell(1,4); 
    ReTime = 1000;
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hl = [];

        hold on
        % plot the CCW first
        % use boundedline to plot which can also skip the nan point
        [hl{1},hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
        set(hl{1},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % plot the flipped CW
        iCondii = CondIComp(2,iCond);
        SampX = 2*pi - SampXAveAveAllAve(iCondii,:);
        [~, I2] = sort(SampX);
        % use boundedline to plot which can also skip the nan point
        [hl{2},hp] = boundedline(SampX(I2),SampYAveAveAllAve(iCondii,I2),SampYAveAveAllStd(iCondii,I2));
        set(hl{2},'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')
        % 
        % % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        % [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondi{iCond}', SampYAveAveAllCondi{iCondii}(:,I2)',...
        %     'true', 0.05, 1000, 'true');
        % F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, deg2rad(25));

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim(deg2rad([-30,30]))
        yticks(deg2rad(-30:15:30))
        yticklabels(-30:15:30)
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        legend([hl{1},hl{2}],CondICompName,'FontSize',17,'Box','off','Location','southeast')

        if iCondi == 1
            xlabel('Targ Direction at Sacc End, deg')
            ylabel('Cen Ang Err rm-Sta (CW flipped), ms')
            % ylabel('Cen Ang Err rm-Sta, deg')
        end

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        % GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW2flipCW_Perm{iCond} = p_values;
        % GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW2flipCW_Perm_Clust{iCond} = clusters;
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end
% GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
% GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
% GroupData.AngErrTargVelBootSDeStaCen.pVals_flipCW2CCW = pVals;

%% 5. Sac Density, CCW to CW, rm stationary trend and centralized

% plot the CCW compare with flipped CW results
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'Sac_Density_CCW2FlipedCW';

    vfPDFSamples = GroupData.klDivgEyeEndVel.vfPDFSamples;
    klDivgEyeEndAve = GroupData.klDivgEyeEndVel.klDivgEyeEndAve;
    klDivgEyeEndSE = GroupData.klDivgEyeEndVel.klDivgEyeEndSE;
    klDivgEyeEndStd = GroupData.klDivgEyeEndVel.klDivgEyeEndStd;
    klDivgEyeEnd = GroupData.klDivgEyeEndVel.klDivgEyeEnd;

    iCondi = 0;

    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hl = [];

        hold on
        % plot the CCW first
        % use boundedline to plot which can also skip the nan point
        [vfPDFSamples1, I1] = sort(mod(vfPDFSamples-pi/2,pi*2));
        [hl{1},hp] = boundedline(vfPDFSamples1,klDivgEyeEndAve(iCond,I1),klDivgEyeEndSE(iCond,I1)); 
        set(hl{1},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % plot the CW
        iCondii = CondIComp(2,iCond);
        % vfPDFSamples2 = 2*pi - vfPDFSamples1;
        [vfPDFSamples2, I2] = sort(2*pi - mod(vfPDFSamples-pi/2,pi*2));
        % use boundedline to plot which can also skip the nan point
        [hl{2},hp] = boundedline(vfPDFSamples2,klDivgEyeEndAve(iCondii,I2),klDivgEyeEndSE(iCondii,I2));
        set(hl{2},'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')
        % 
        % % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        % [clusters, p_values, ~, ~ ] = permutest_omitNan(klDivgEyeEnd{iCond}(:,I2)', klDivgEyeEnd{iCondii}(:,I2)',...
        %     'true', 0.05, 1000, 'true');
        % F_CartPlotSigBar_Cluster(clusters, vfPDFSamples1, p_values, 0.05, 0.3);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-0.15,0.3])
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        yline(0,'LineWidth',1.5,'LineStyle',':')

        % legend([hl{1},hl{2}],CondICompName,'FontSize',17,'Box','off','Location','southeast')

        if iCondi == 1
            xlabel('Sac End, deg')
            ylabel('KL-Divg Eye End, ms')
            % ylabel('Cen Ang Err rm-Sta, deg')
        end

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        GroupData.klDivgEyeEndVel.pVals_CCW2flipCW_Perm{iCond} = p_values;
        GroupData.klDivgEyeEndVel.pVals_CCW2flipCW_Perm_Clust{iCond} = clusters;
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end
% GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
% GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
% GroupData.AngErrTargVelBootSDeStaCen.pVals_flipCW2CCW = pVals;


%% 6. Sac Density, CCW to CW, rm stationary trend and centralized

% plot the CCW compare with flipped CW results
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'Sac_Density_CCW2FlipedCW';

    vfPDFSamples = GroupData.klDivgEyeEndVel.vfPDFSamples;
    klDivgEyeEndAve = GroupData.klDivgEyeEndVel.klDivgEyeEndAve;
    klDivgEyeEndSE = GroupData.klDivgEyeEndVel.klDivgEyeEndSE;
    klDivgEyeEndStd = GroupData.klDivgEyeEndVel.klDivgEyeEndStd;
    klDivgEyeEnd = GroupData.klDivgEyeEndVel.klDivgEyeEnd;

    iCondi = 0;

    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hl = [];

        p_values = GroupData.klDivgEyeEndVel.pVals_CCW2flipCW_Perm{iCond};
        clusters = GroupData.klDivgEyeEndVel.pVals_CCW2flipCW_Perm_Clust{iCond};

        % plot the CCW first
        % % use boundedline to plot which can also skip the nan point
        % [vfPDFSamples1, I1] = sort(mod(vfPDFSamples-pi/2,pi*2));
        % [hl{1},hp] = boundedline(vfPDFSamples1,klDivgEyeEndAve(iCond,I1),klDivgEyeEndSE(iCond,I1)); 
        % set(hl{1},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        % set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:))
        hold on
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) + klDivgEyeEndSE(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) - klDivgEyeEndSE(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');

        % plot the CW
        iCondii = CondIComp(2,iCond);
        % vfPDFSamples2 = 2*pi - vfPDFSamples1;
        vfPDFSamples2 = mod((2*pi - mod(vfPDFSamples-pi/2,pi*2))+pi/2,pi*2);
        % % use boundedline to plot which can also skip the nan point
        % [hl{2},hp] = boundedline(vfPDFSamples2,klDivgEyeEndAve(iCondii,I2),klDivgEyeEndSE(iCondii,I2));
        % set(hl{2},'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        % set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')
        polarplot(vfPDFSamples2,klDivgEyeEndAve(iCondii,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:),'LineStyle',':')
        polarplot(vfPDFSamples2,klDivgEyeEndAve(iCondii,:) + klDivgEyeEndSE(iCondii,:),'LineWidth',1.5,'Color',colorRGB(iCondii,:),'LineStyle','--');
        polarplot(vfPDFSamples2,klDivgEyeEndAve(iCondii,:) - klDivgEyeEndSE(iCondii,:),'LineWidth',1.5,'Color',colorRGB(iCondii,:),'LineStyle','--');
        % 
        % % % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        % [clusters, p_values, ~, ~ ] = permutest_omitNan(klDivgEyeEnd{iCond}(:,I2)', klDivgEyeEnd{iCondii}(:,I2)',...
        %     'true', 0.05, 1000, 'true');
        % F_CartPlotSigBar_Cluster(clusters, vfPDFSamples1, p_values, 0.05, 0.3);

        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        rlim([-0.1,0.2])

        % GroupData.klDivgEyeEndVel.pVals_CCW2flipCW_Perm{iCond} = p_values;
        % GroupData.klDivgEyeEndVel.pVals_CCW2flipCW_Perm_Clust{iCond} = clusters;
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end
% GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
% GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
% GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
% GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
% GroupData.AngErrTargVelBootSDeStaCen.pVals_flipCW2CCW = pVals;