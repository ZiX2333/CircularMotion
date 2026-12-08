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
% Adjusted on Jan 19 2026
%   Plot the similar figure for apm error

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

%% 1. plot all the subjects data together with mean value across and sigbar, 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Targ_2E_XY_DeSta_BootS_Shuff_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,7); 
    SampYAveAveAllCondi = cell(1,7);
    ShuffYAveAveAllCondi = cell(1,7);
    pVals = cell(1,7);
    ReTime = 1000;
    for iCond = CondI(2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];

        for iSubj = 1:SubjSize
            AmpErrTargVelBootS = DataAll1(iSubj).sbd.AmpErrTargVelBootS_DeSta_Cen;
            AmpErrTargVelShuff = DataAll1(iSubj).sbd.AmpErrTargVelShuff_DeSta_Cen;

            % load the bootstrap result
            SampXAveAve = AmpErrTargVelBootS(iCond).SampXAveAve(:,1:end-1);
            SampYAveAve = AmpErrTargVelBootS(iCond).SampYAveAve(:,1:end-1);
            % load the shuff result for the future comparision
            ShuffYAveAve = AmpErrTargVelShuff(iCond).ShuffYAveAve(:,1:end-1);
            
            % sort the result
            [SampXAveAve, I] = sort(SampXAveAve);
            SampYAveAve = SampYAveAve(I);
            ShuffYAveAve = ShuffYAveAve(I);
            
            % combine the result
            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
            ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

            % plot the mean value for each subj
            plot(SampXAveAve,SampYAveAve,'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',2)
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
        
        yline(0,'k--','LineWidth',1)

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),ShuffYAveAveAllStd(iCond,:));
        set(hl,'color','k','LineStyle','--','LineWidth',1);
        set(hp,'FaceColor','k','FaceAlpha',0.3,'EdgeColor','none')

        % plot the significance bar
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
            % SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond});
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 2.5);

        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAll', ShuffYAveAveAll',...
            'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, 1.5);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-3, 3])

        if iCond == 2
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Sacc End Amplitude Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Perm{iCond} = p_values;
        % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Perm_Clust{iCond} = clusters;
    end
    % GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    % GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    % GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllStd = ShuffYAveAveAllStd;
    GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllSE = ShuffYAveAveAllSE;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Boots = pVals;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_ttest_BHfdr = pVals;
%     GroupStatR.pVals_AmpErr_AllCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 2. plot the ave ending error in polar plot
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Targ_2E_Polar_DeSta_BootS_Shuff_SigBar';

    RV = [1,1.2,1.4];

    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = 0;
        for iCond = CondIComp(iDir,2:end)
            iCondi = iCondi+1;
            % plot the result saved above
            TV = mod(SampXAveAveAllAve(iCond,:)+pi/2,2*pi); %theta value
            TV = [TV,TV(1)];
            RV1 = [SampYAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,1)];
            RV2 = [SampYAveAveAllSE(iCond,:),SampYAveAveAllSE(iCond,1)];

            % plot the first fline
            polarplot(TV,RV1,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
            hold on
            polarplot(TV,RV1-RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
            polarplot(TV,RV1+RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);

            % add the significance
            pV = [pVals{iCond},pVals{iCond}(1)];
            F_PolarPlotSigBar(TV, pV, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6]);
        end

        polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)

        hold off

        rlim([-1.5,1.5]);

        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',16)
    end
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end

%% 3. plot all the subjects data together with mean value across and sigbar, Combine CCW and CW 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Targ_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = []; 
    ShuffYAveAveAllAve = []; ShuffYAveAveAllStd = []; ShuffYAveAveAllSE = [];
    ShuffYAveAllAve = []; ShuffYAveAllStd = []; SampYAveAllAve = []; SampYAveAllStd = [];

    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    pVals = cell(1,4); seeds = cell(1,4);
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
        SampYAveAll = []; ShuffYAveAll = [];

        for iSubj = 1:SubjSize
            AmpErrTargSpdBootS = DataAll1(iSubj).sbd.AmpErrTargVelBootS_DeSta_Cen_Comb;
            AmpErrTargSpdShuff = DataAll1(iSubj).sbd.AmpErrTargVelShuff_DeSta_Cen_Comb;

            % load all repetitions
            SampYAve = AmpErrTargSpdBootS(iCond).SampYAve(:,1:end-1);
            ShuffYAve = AmpErrTargSpdShuff(iCond).ShuffYAve(:,1:end-1);

            % load the bootstrap result
            SampXAveAve = AmpErrTargSpdBootS(iCond).SampXAveAve(:,1:end-1);
            SampYAveAve = AmpErrTargSpdBootS(iCond).SampYAveAve(:,1:end-1);
            % load the shuff result for the future comparision
            ShuffYAveAve = AmpErrTargSpdShuff(iCond).ShuffYAveAve(:,1:end-1);
            
            % sort the result
            [SampXAveAve, I] = sort(SampXAveAve);
            SampYAveAve = SampYAveAve(I);
            ShuffYAveAve = ShuffYAveAve(I);
            SampYAve = SampYAve(:,I);
            ShuffYAve = ShuffYAve(:,I);

            % combine the result
            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
            ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];
            SampYAveAll = [SampYAveAll;SampYAve];
            ShuffYAveAll = [ShuffYAveAll;ShuffYAve];

            % plot the mean value for each subj
            plot(SampXAveAve,SampYAveAve,'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',2)
        end
        SampXAveAveAllCondi{iCond} = SampXAveAveAll;
        SampYAveAveAllCondi{iCond} = SampYAveAveAll;
        ShuffYAveAveAllCondi{iCond} = ShuffYAveAveAll;
        SampYAveAllCondi{iCond} = SampYAveAll;
        ShuffYAveAllCondi{iCond} = ShuffYAveAll;

        % plot all subject's data
        SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
        SampYAveAveAllAve(iCond,:) = mean(SampYAveAveAll,'omitmissing');
        SampYAveAveAllStd(iCond,:) = std(SampYAveAveAll,'omitmissing');
        SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        SampYAveAllAve(iCond,:) = mean(SampYAveAll,'omitmissing');
        SampYAveAllStd(iCond,:) = std(SampYAveAll,'omitmissing');
        ShuffYAveAveAllAve(iCond,:) = mean(ShuffYAveAveAll,'omitmissing');
        ShuffYAveAveAllStd(iCond,:) = std(ShuffYAveAveAll,'omitmissing');
        ShuffYAveAveAllSE(iCond,:) = ShuffYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        ShuffYAveAllAve(iCond,:) = mean(ShuffYAveAll,'omitmissing');
        ShuffYAveAllStd(iCond,:) = std(ShuffYAveAll,'omitmissing');
        
        % yline(0,'k--','LineWidth',1)

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAllAve(iCond,:),SampYAveAllStd(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),ShuffYAveAllAve(iCond,:),ShuffYAveAllStd(iCond,:));
        set(hl,'color','k','LineStyle','--','LineWidth',1);
        set(hp,'FaceColor','k','FaceAlpha',0.3,'EdgeColor','none')

        % % plot the significance bar
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
        % %     SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        % % pVals{iCond} = F_BootSStat_OneSamp_pV6_CircMean(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_TwoSamp_pV8_pCorr(SampYAveAveAll, ShuffYAveAveAll);
        % % [pVals{iCond}, seeds{iCond}] = F_BootSStat_TwoSamp_pV7(SampYAveAveAll, ShuffYAveAveAll, SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:),ReTime);
        % % pVals{iCond} = F_BootSStat_TwoSamp_pV5(SampYAveAveAll, zeros(size(SampYAveAveAll)),...
        % %     SampYAveAveAllAve(iCond,:), zeros(size(SampYAveAveAllAve(iCond,:))),ReTime);
        % % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond},'BHFDR', true);
        % % pVals{iCond} = mafdr(pVals{iCond});
        % % [~,~,~,pVals{iCond}] = fdr_bh(pVals{iCond},0.05);
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,:), pVals{iCond}, 0.05, 1.8);

        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAllCondi{iCond}', ShuffYAveAllCondi{iCond}',...
            'true', 0.001, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.001, 1.5);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-2, 2])

        if iCond == 2
            xlabel('Targ Direction at Sacc End, deg')
            ylabel('Sacc End Amplitude Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Perm_AllBoots{iCond} = p_values;
        GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Perm_Clust_AllBoots{iCond} = clusters;
    end
    % GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    % GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    % GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    % GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    % GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    % GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    % GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    % GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    % GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAveAllStd = ShuffYAveAveAllStd;
    % GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAveAllSE = ShuffYAveAveAllSE;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAllCondi = SampYAveAllCondi;
    GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAllCondi = ShuffYAveAllCondi;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAllAve = SampYAveAllAve;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAllStd = SampYAveAllStd;
    GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAllAve = ShuffYAveAllAve;
    GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAllStd = ShuffYAveAllStd;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots = pVals;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_ttest_BHfdr = pVals;


%     GroupStatR.pVals_AmpErr_CombCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4. plot the ave amplitude error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Targ_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = [1 1.1 1.2];

    pVals = GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Perm;
    clusters = GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Perm_Clust;
    SampYAveAveAllAve = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve;
    SampYAveAveAllStd = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllStd;
    SampXAveAveAllAve = GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllAve;
    SampYAveAveAllCondi = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi;
    ShuffYAveAveAllCondi = GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAveAllCondi;
    
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        % plot the result saved above
        TV = mod(SampXAveAveAllAve(iCond,:)+pi/2,2*pi); %theta value
        TV = [TV,TV(1)];
        RV1 = [SampYAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,1)];
        RV2 = [SampYAveAveAllStd(iCond,:),SampYAveAveAllStd(iCond,1)];
    
        % plot the first fline
        polarplot(TV,RV1,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
        hold on
        polarplot(TV,RV1-RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
        polarplot(TV,RV1+RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
    
        % add the significance
        F_PolarPlotSigBar_Cluster(clusters{iCond}, TV, pVals{iCond}, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6]);
    end

    % plot the all spd average
    SampYAveAveAllCondiAllSpd = [SampYAveAveAllCondi{2}; SampYAveAveAllCondi{3}; SampYAveAveAllCondi{4}];
    ShuffYAveAveAllCondiAllSpd = [ShuffYAveAveAllCondi{2}; ShuffYAveAveAllCondi{3}; ShuffYAveAveAllCondi{4}];
    [clustersAllSpd, p_valuesAllSpd, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondiAllSpd', ShuffYAveAveAllCondiAllSpd',...
        'true', 0.05, 1000, 'true');
    F_PolarPlotSigBar_Cluster(clustersAllSpd, TV, p_valuesAllSpd, 0.05, 1.3,'k');

    
    polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)
    
    hold off
    
    rlim([-1.5,1.35]);

    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5. plot all the subjects data together with mean value across and sigbar, 0mean, CCW with flipped CW
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Targ_2E_XY_DeSta_BootS_Shuff_SigBar';
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        % for CCW
        SampXAveAveAll1 = GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllCondi{iCond};
        SampYAveAveAll1 = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond};
        ShuffYAveAveAll1 = GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi{iCond};

        % for CW
        SampXAveAveAll2 = GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllCondi{iCond+3};
        SampYAveAveAll2 = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond+3};
        ShuffYAveAveAll2 = GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi{iCond+3};
        % flip the CW
        SampXAveAveAll2 = 2*pi- SampXAveAveAll2;
        [SampXAveAveAll2,I] = sort(SampXAveAveAll2,2);
        SampYAveAveAll2 = SampYAveAveAll2(:,I(1,:));
        ShuffYAveAveAll2 = ShuffYAveAveAll2(:,I(1,:));

        % put CCW and CW together
        SampXAveAveAll = [SampXAveAveAll1; SampXAveAveAll2];
        SampYAveAveAll = [SampYAveAveAll1; SampYAveAveAll2];
        ShuffYAveAveAll = [ShuffYAveAveAll1; ShuffYAveAveAll2];
        
        % plot all subject's data
        plot(SampXAveAveAll',SampYAveAveAll','color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',2)
        
        yline(0,'k--','LineWidth',1)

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

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),ShuffYAveAveAllStd(iCond,:));
        set(hl,'color','k','LineStyle','--','LineWidth',1);
        set(hp,'FaceColor','k','FaceAlpha',0.3,'EdgeColor','none')

        % plot the significance bar
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
            % SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond});
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 2.5);

        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAll', ShuffYAveAveAll',...
            'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, 1.5);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-3, 3])

        if iCond == 2
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Sacc End Amplitude Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_Perm{iCond} = p_values;
        GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_Perm_Clust{iCond} = clusters;
    end

    GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllCondi_CCW_fCW = SampXAveAveAllCondi;
    GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllCondi_CCW_fCW = SampYAveAveAllCondi;
    GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi_CCW_fCW = ShuffYAveAveAllCondi;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllAve_CCW_fCW = SampXAveAveAllAve;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllAve_CCW_fCW = SampYAveAveAllAve;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllStd_CCW_fCW = SampYAveAveAllStd;
    % GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllSE_CCW_fCW = SampYAveAveAllSE;
    % GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllAve_CCW_fCW = ShuffYAveAveAllAve;
    % GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllStd_CCW_fCW = ShuffYAveAveAllStd;
    % GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllSE_CCW_fCW = ShuffYAveAveAllSE;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Boots = pVals;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.AmpErrTargVelBootSDeStaCen.pVals_2Shuff_ttest_BHfdr = pVals;
%     GroupStatR.pVals_AmpErr_AllCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 6. plot the ave ending error in polar plot, 0mean, CCW with flipped CW
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Targ_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = [1.35 1.45 1.55];
    % RV = [0.84 0.91 0.98];


    pVals = GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_Perm;
    clusters = GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_Perm_Clust;
    SampYAveAveAllAve = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllAve_CCW_fCW;
    SampYAveAveAllStd = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllStd_CCW_fCW;
    SampXAveAveAllAve = GroupData.AmpErrTargVelBootSDeStaCen.SampXAveAveAllAve_CCW_fCW;
    SampYAveAveAllCondi = GroupData.AmpErrTargVelBootSDeStaCen.SampYAveAveAllCondi_CCW_fCW;
    ShuffYAveAveAllCondi = GroupData.AmpErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi_CCW_fCW;

    p_valuesAllSpd = GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_AllSpd_Perm;
    clustersAllSpd = GroupData.AmpErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_AllSpd_Perm_Clust;
    
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        % plot the result saved above
        TV = mod(SampXAveAveAllAve(iCond,:)+pi/2,2*pi); %theta value
        TV = [TV,TV(1)];
        RV1 = [SampYAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,1)];
        RV2 = [SampYAveAveAllStd(iCond,:),SampYAveAveAllStd(iCond,1)];
    
        % plot the first fline
        polarplot(TV,RV1,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
        hold on
        polarplot(TV,RV1-RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
        polarplot(TV,RV1+RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
    
        % add the significance
        F_PolarPlotSigBar_Cluster(clusters{iCond}, TV, pVals{iCond}, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6]);
    end

    % % plot the all spd average
    % SampYAveAveAllCondiAllSpd = [SampYAveAveAllCondi{2}; SampYAveAveAllCondi{3}; SampYAveAveAllCondi{4}];
    % ShuffYAveAveAllCondiAllSpd = [ShuffYAveAveAllCondi{2}; ShuffYAveAveAllCondi{3}; ShuffYAveAveAllCondi{4}];
    % [clustersAllSpd, p_valuesAllSpd, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondiAllSpd', ShuffYAveAveAllCondiAllSpd',...
    %     'true', 0.05, 1000, 'true');
    % 

    F_PolarPlotSigBar_Cluster(clustersAllSpd, TV, p_valuesAllSpd, 0.05, 1.65,'k');

    
    polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)
    
    hold off
    
    rlim([-1.5,1.7]);

    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5 plot all the subjects data together with mean value across and sigbar, 0mean
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Eye_2E_XY_DeSta_BootS_Shuff_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,7); 
    SampYAveAveAllCondi = cell(1,7);
    ShuffYAveAveAllCondi = cell(1,7);
    pVals = cell(1,7);
    ReTime = 1000;
    for iCond = CondI(2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];

        for iSubj = 1:SubjSize
            AmpErrEyeVelBootS = DataAll1(iSubj).sbd.AmpErrEyeVelBootS_DeSta_Cen;
            AmpErrEyeVelShuff = DataAll1(iSubj).sbd.AmpErrEyeVelShuff_DeSta_Cen;

            % load the bootstrap result
            SampXAveAve = AmpErrEyeVelBootS(iCond).SampXAveAve;
            SampYAveAve = AmpErrEyeVelBootS(iCond).SampYAveAve;
            % load the shuff result for the future comparision
            ShuffYAveAve = AmpErrEyeVelShuff(iCond).ShuffYAveAve;
            % combine the result
            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
            ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

            % sort the result
            [SampXAveAve, I] = sort(SampXAveAve);
            SampYAveAve = SampYAveAve(I);
            ShuffYAveAve = ShuffYAveAve(I);

            % plot the mean value for each subj
            plot(SampXAveAve,SampYAveAve,'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',2)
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
        
        yline(0,'k--','LineWidth',1)

        % sort the result
        [~, I] = sort(SampXAveAveAllAve(iCond,:));
        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,I),SampYAveAveAllAve(iCond,I),SampYAveAveAllSE(iCond,I));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % plot the significance bar
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
            % SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond});
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 2.5);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-3, 3])

        if iCond == 2
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('Sacc End Amplitude Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    GroupStatR.pVals_AmpErr_AllCondi = pVals;
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end

%% 6 plot the ave ending error in polar plot
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Eye_2E_Polar_DeSta_BootS_Shuff_SigBar';

    RV = [1,1.2,1.4];

    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = 0;
        for iCond = CondIComp(iDir,2:end)
            iCondi = iCondi+1;
            % plot the result saved above
            TV = mod(SampXAveAveAllAve(iCond,:)+pi/2,2*pi); %theta value
            TV = [TV,TV(1)];
            RV1 = [SampYAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,1)];
            RV2 = [SampYAveAveAllSE(iCond,:),SampYAveAveAllSE(iCond,1)];

            % plot the first fline
            polarplot(TV,RV1,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
            hold on
            polarplot(TV,RV1-RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
            polarplot(TV,RV1+RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);

            % add the significance
            pV = [pVals{iCond},pVals{iCond}(1)];
            F_PolarPlotSigBar(TV, pV, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6]);
        end

        polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)

        hold off

        rlim([-1.5,1.5]);

        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',16)
    end
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end

%% 7 plot all the subjects data together with mean value across and sigbar, Combine CCW and CW 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Eye_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    pVals = cell(1,4); seeds = cell(1,4);
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];

        for iSubj = 1:SubjSize
            AmpErrEyeSpdBootS = DataAll1(iSubj).sbd.AmpErrEyeSpdBootS_DeSta_Comb_Cen;
            AmpErrEyeSpdShuff = DataAll1(iSubj).sbd.AmpErrEyeSpdShuff_DeSta_Comb_Cen;

            % load the bootstrap result
            SampXAveAve = SacEndErrAngBootS(iCond).SampXAveAve(:,1:end-1);
            SampYAveAve = SacEndErrAngBootS(iCond).SampYAveAve(:,1:end-1);
            % load the shuff result for the future comparision
            ShuffYAveAve = SacEndErrAngShuff(iCond).ShuffYAveAve(:,1:end-1);
            
            % sort the result
            [SampXAveAve, I] = sort(SampXAveAve);
            SampYAveAve = SampYAveAve(I);
            ShuffYAveAve = ShuffYAveAve(I);

            % combine the result
            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
            ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

            % plot the mean value for each subj
            plot(SampXAveAve,SampYAveAve,'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',2)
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
        
        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllSE(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % plot the significance bar
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
        %     SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        % pVals{iCond} = F_BootSStat_OneSamp_pV6_CircMean(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_TwoSamp_pV8_pCorr(SampYAveAveAll, ShuffYAveAveAll);
        [pVals{iCond}, seeds{iCond}] = F_BootSStat_TwoSamp_pV5(SampYAveAveAll, ShuffYAveAveAll, SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:),ReTime);
        % pVals{iCond} = F_BootSStat_TwoSamp_pV5(SampYAveAveAll, zeros(size(SampYAveAveAll)),...
        %     SampYAveAveAllAve(iCond,:), zeros(size(SampYAveAveAllAve(iCond,:))),ReTime);
        % do the FDR correction
        pVals{iCond} = mafdr(pVals{iCond},'BHFDR', true);
        % pVals{iCond} = mafdr(pVals{iCond});
        % [~,~,~,pVals{iCond}] = fdr_bh(pVals{iCond},0.05);
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,:), pVals{iCond}, 0.05, 2.5);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-3, 3])

        if iCond == 2
            xlabel('Saccade Direction at Sacc End, deg')
            ylabel('Sacc End Amplitude Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    % GroupStatR.pVals_AmpErr_CombCondi = pVals;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    GroupData.AmpErrTargSpdBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr = pVals;
    GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_seeds_BHfdr = seeds;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_ttest_BHfdr = pVals;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_ttest_BHfdr_seeds = seeds;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 8 plot the ave ending error in polar plot
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Eye_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = [1.2,1.3,1.4]-0.5;
    
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        % plot the result saved above
        TV = mod(SampXAveAveAllAve(iCond,:)+pi/2,2*pi); %theta value
        TV = [TV,TV(1)];
        RV1 = [SampYAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,1)];
        RV2 = [SampYAveAveAllSE(iCond,:),SampYAveAveAllSE(iCond,1)];
    
        % plot the first fline
        polarplot(TV,RV1,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
        hold on
        polarplot(TV,RV1-RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
        polarplot(TV,RV1+RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
    
        % add the significance
        pV = [pVals{iCond},pVals{iCond}(1)];
        F_PolarPlotSigBar(TV, pV, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6]);
    end
    
    polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)
    
    hold off
    
    rlim([-1.2,1]);

    title(CondICompName{iDir},'FontWeight','normal')
    set(gca,'FontSize',16)
    saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
end

%% 9. plot all the subjects data together with mean value across and sigbar, Combine CCW and CW 0mean, Eye loc
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Eye_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = []; 
    ShuffYAveAveAllAve = []; ShuffYAveAveAllStd = []; ShuffYAveAveAllSE = [];
    ShuffYAveAllAve = []; ShuffYAveAllStd = []; SampYAveAllAve = []; SampYAveAllStd = [];

    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    pVals = cell(1,4); seeds = cell(1,4);
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
        SampYAveAll = []; ShuffYAveAll = [];

        for iSubj = 1:SubjSize
            AmpErrEyeSpdBootS = DataAll1(iSubj).sbd.AmpErrEyeVelBootS_DeSta_Cen_Comb;
            AmpErrEyeSpdShuff = DataAll1(iSubj).sbd.AmpErrEyeVelShuff_DeSta_Cen_Comb;

            % load all repetitions
            SampYAve = AmpErrEyeSpdBootS(iCond).SampYAve(:,1:end-1);
            ShuffYAve = AmpErrEyeSpdShuff(iCond).ShuffYAve(:,1:end-1);

            % load the bootstrap result
            SampXAveAve = AmpErrEyeSpdBootS(iCond).SampXAveAve(:,1:end-1);
            SampYAveAve = AmpErrEyeSpdBootS(iCond).SampYAveAve(:,1:end-1);
            % load the shuff result for the future comparision
            ShuffYAveAve = AmpErrEyeSpdShuff(iCond).ShuffYAveAve(:,1:end-1);
            
            % sort the result
            [SampXAveAve, I] = sort(SampXAveAve);
            SampYAveAve = SampYAveAve(I);
            ShuffYAveAve = ShuffYAveAve(I);
            SampYAve = SampYAve(:,I);
            ShuffYAve = ShuffYAve(:,I);

            % combine the result
            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
            ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];
            SampYAveAll = [SampYAveAll;SampYAve];
            ShuffYAveAll = [ShuffYAveAll;ShuffYAve];

            % plot the mean value for each subj
            plot(SampXAveAve,SampYAveAve,'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',2)
        end
        SampXAveAveAllCondi{iCond} = SampXAveAveAll;
        SampYAveAveAllCondi{iCond} = SampYAveAveAll;
        ShuffYAveAveAllCondi{iCond} = ShuffYAveAveAll;
        SampYAveAllCondi{iCond} = SampYAveAll;
        ShuffYAveAllCondi{iCond} = ShuffYAveAll;

        % plot all subject's data
        SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
        SampYAveAveAllAve(iCond,:) = mean(SampYAveAveAll,'omitmissing');
        SampYAveAveAllStd(iCond,:) = std(SampYAveAveAll,'omitmissing');
        SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        SampYAveAllAve(iCond,:) = mean(SampYAveAll,'omitmissing');
        SampYAveAllStd(iCond,:) = std(SampYAveAll,'omitmissing');
        ShuffYAveAveAllAve(iCond,:) = mean(ShuffYAveAveAll,'omitmissing');
        ShuffYAveAveAllStd(iCond,:) = std(ShuffYAveAveAll,'omitmissing');
        ShuffYAveAveAllSE(iCond,:) = ShuffYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        ShuffYAveAllAve(iCond,:) = mean(ShuffYAveAll,'omitmissing');
        ShuffYAveAllStd(iCond,:) = std(ShuffYAveAll,'omitmissing');
        
        % yline(0,'k--','LineWidth',1)

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),ShuffYAveAveAllStd(iCond,:));
        set(hl,'color','k','LineStyle','--','LineWidth',1);
        set(hp,'FaceColor','k','FaceAlpha',0.3,'EdgeColor','none')

        % % plot the significance bar
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
        % %     SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        % % pVals{iCond} = F_BootSStat_OneSamp_pV6_CircMean(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_TwoSamp_pV8_pCorr(SampYAveAveAll, ShuffYAveAveAll);
        % % [pVals{iCond}, seeds{iCond}] = F_BootSStat_TwoSamp_pV7(SampYAveAveAll, ShuffYAveAveAll, SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:),ReTime);
        % % pVals{iCond} = F_BootSStat_TwoSamp_pV5(SampYAveAveAll, zeros(size(SampYAveAveAll)),...
        % %     SampYAveAveAllAve(iCond,:), zeros(size(SampYAveAveAllAve(iCond,:))),ReTime);
        % % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond},'BHFDR', true);
        % % pVals{iCond} = mafdr(pVals{iCond});
        % % [~,~,~,pVals{iCond}] = fdr_bh(pVals{iCond},0.05);
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,:), pVals{iCond}, 0.05, 1.8);

        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondi{iCond}', ShuffYAveAveAllCondi{iCond}',...
            'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, 1.5);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-2, 2])

        if iCond == 2
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('Sacc End Amplitude Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        GroupData.AmpErrEyeSpdBootSDeStaCen.pVals_2Shuff_Perm{iCond} = p_values;
        GroupData.AmpErrEyeSpdBootSDeStaCen.pVals_2Shuff_Perm_Clust{iCond} = clusters;
    end
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    GroupData.AmpErrEyeSpdBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    GroupData.AmpErrEyeSpdBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    GroupData.AmpErrEyeSpdBootSDeStaCen.ShuffYAveAveAllStd = ShuffYAveAveAllStd;
    GroupData.AmpErrEyeSpdBootSDeStaCen.ShuffYAveAveAllSE = ShuffYAveAveAllSE;
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAllCondi = SampYAveAllCondi;
    GroupData.AmpErrEyeSpdBootSDeStaCen.ShuffYAveAllCondi = ShuffYAveAllCondi;
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAllAve = SampYAveAllAve;
    GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAllStd = SampYAveAllStd;
    GroupData.AmpErrEyeSpdBootSDeStaCen.ShuffYAveAllAve = ShuffYAveAllAve;
    GroupData.AmpErrEyeSpdBootSDeStaCen.ShuffYAveAllStd = ShuffYAveAllStd;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots = pVals;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.AmpErrTargSpdBootSDeStaCen.pVals_2Shuff_ttest_BHfdr = pVals;


%     GroupStatR.pVals_AmpErr_CombCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4. plot the ave ending error in polar plot, Eye loc
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacAmpErr_Targ_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    % RV = [1 1.1 1.2];
    RV = [0.6, 0.65, 0.7];

    pVals = GroupData.AmpErrEyeSpdBootSDeStaCen.pVals_2Shuff_Perm;
    clusters = GroupData.AmpErrEyeSpdBootSDeStaCen.pVals_2Shuff_Perm_Clust;
    SampYAveAveAllAve = GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllAve;
    SampYAveAveAllStd = GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllStd;
    SampXAveAveAllAve = GroupData.AmpErrEyeSpdBootSDeStaCen.SampXAveAveAllAve;
    SampYAveAveAllCondi = GroupData.AmpErrEyeSpdBootSDeStaCen.SampYAveAveAllCondi;
    ShuffYAveAveAllCondi = GroupData.AmpErrEyeSpdBootSDeStaCen.ShuffYAveAveAllCondi;
    
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        % plot the result saved above
        TV = mod(SampXAveAveAllAve(iCond,:)+pi/2,2*pi); %theta value
        TV = [TV,TV(1)];
        RV1 = [SampYAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,1)];
        RV2 = [SampYAveAveAllSE(iCond,:),SampYAveAveAllSE(iCond,1)];
    
        % plot the first fline
        polarplot(TV,RV1,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);
        hold on
        polarplot(TV,RV1-RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
        polarplot(TV,RV1+RV2,'color',[colorRGB1(iCond,:),0.7],'LineStyle','-','LineWidth',2);
    
        % add the significance
        F_PolarPlotSigBar_Cluster(clusters{iCond}, TV, pVals{iCond}, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6]);
    end

    % plot the all spd average
    SampYAveAveAllCondiAllSpd = [SampYAveAveAllCondi{2}; SampYAveAveAllCondi{3}; SampYAveAveAllCondi{4}];
    ShuffYAveAveAllCondiAllSpd = [ShuffYAveAveAllCondi{2}; ShuffYAveAveAllCondi{3}; ShuffYAveAveAllCondi{4}];
    [clustersAllSpd, p_valuesAllSpd, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondiAllSpd', ShuffYAveAveAllCondiAllSpd',...
        'true', 0.05, 1000, 'true');
    F_PolarPlotSigBar_Cluster(clustersAllSpd, TV, p_valuesAllSpd, 0.05, 0.75,'k');

    GroupData.AmpErrEyeSpdBootSDeStaCen.pVals_2Shuff_AllSpd_Perm = p_valuesAllSpd;
    GroupData.AmpErrEyeSpdBootSDeStaCen.pVals_2Shuff_AllSpd_Perm_Clust = clustersAllSpd;

    
    polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)
    
    hold off
    
    rlim([-1,0.8]);

    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end
