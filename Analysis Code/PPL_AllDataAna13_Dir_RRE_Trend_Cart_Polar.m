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
%   Plot the sig bar of the averaged result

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
    SaveName = 'SacEndErr_Tar_2E_XY_DeSta_BootS_Shuff_SigBar';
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
            AngErrTargVelBootS = DataAll1(iSubj).sbd.AngErrTargVelBootS_DeSta_Cen;
            AngErrTargVelShuff = DataAll1(iSubj).sbd.AngErrTargVelShuff_DeSta_Cen;

            % load the bootstrap result
            SampXAveAve = AngErrTargVelBootS(iCond).SampXAveAve(:,1:end-1);
            SampYAveAve = AngErrTargVelBootS(iCond).SampYAveAve(:,1:end-1);
            % load the shuff result for the future comparision
            ShuffYAveAve = AngErrTargVelShuff(iCond).ShuffYAveAve(:,1:end-1);
            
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
        SampYAveAveAllAve(iCond,:) = circ_mean_nan(SampYAveAveAll);
        SampYAveAveAllStd(iCond,:) = circ_std_nan(SampYAveAveAll);
        SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        ShuffYAveAveAllAve(iCond,:) = circ_mean_nan(ShuffYAveAveAll);
        ShuffYAveAveAllStd(iCond,:) = circ_std_nan(ShuffYAveAveAll);
        ShuffYAveAveAllSE(iCond,:) = ShuffYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        
        yline(0,'k--','LineWidth',1)

        % sort the result
        [~, I] = sort(SampXAveAveAllAve(iCond,:));
        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,I),SampYAveAveAllAve(iCond,I),SampYAveAveAllSE(iCond,I));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),ShuffYAveAveAllStd(iCond,:));
        set(hl,'color','k','LineStyle','--','LineWidth',1);
        set(hp,'FaceColor','k','FaceAlpha',0.3,'EdgeColor','none')

        % % plot the significance bar
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
        %     % SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        % % do the FDR correction
        % % pVals{iCond} = mafdr(pVals{iCond});
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, deg2rad(40));

        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAll', ShuffYAveAveAll',...
            'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, deg2rad(40));
        
        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim(deg2rad([-30,50]))
        yticks(deg2rad(-30:15:30))
        yticklabels(-30:15:30)

        if iCond == 2
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Sacc End Direction Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        GroupData.AngErrTargVelBootSDeStaCen.pVals_2Shuff_Perm{iCond} = p_values;
        GroupData.AngErrTargVelBootSDeStaCen.pVals_2Shuff_Perm_Clust{iCond} = clusters;
    end
    GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllStd = ShuffYAveAveAllStd;
    GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllSE = ShuffYAveAveAllSE;
    % GroupStatR.pVals_AllCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 2. plot the ave ending error in polar plot
SecNum = SecNum+1;
if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacEndErr_Tar_2E_Polar_DeSta_BootS_Shuff_SigBar';

    RV = deg2rad([12, 13, 14]);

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

        rlim(deg2rad([-15,15]));
        rticks(deg2rad([-10,0,10]))
        rticklabels({'-10°','0°','10°'})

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
    SaveName = 'SacEndErr_Tar_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = []; ShuffYAveAveAllAve = [];
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    SampYAveAllCondi = cell(1,4);
    ShuffYAveAllCondi = cell(1,4);
    pVals = cell(1,4); seeds = cell(1,4);
    % pVals = GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr;
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = []; SampYAveAll = []; ShuffYAveAll = [];

        for iSubj = 1:SubjSize
            AngErrTargVelBootS = DataAll1(iSubj).sbd.AngErrTargVelBootS_DeSta_Cen_Comb;
            AngErrTargVelShuff = DataAll1(iSubj).sbd.AngErrTargVelShuff_DeSta_Cen_Comb;

            % SampXAve = SacEndErrAngBootS(iCond).SampXAve(:,1:end-1);
            SampYAve = AngErrTargVelBootS(iCond).SampYAve(:,1:end-1);
            ShuffYAve = AngErrTargVelShuff(iCond).ShuffYAve(:,1:end-1);

            % load the bootstrap result
            SampXAveAve = AngErrTargVelBootS(iCond).SampXAveAve(:,1:end-1);
            SampYAveAve = AngErrTargVelBootS(iCond).SampYAveAve(:,1:end-1);
            % load the shuff result for the future comparision
            ShuffYAveAve = AngErrTargVelShuff(iCond).ShuffYAveAve(:,1:end-1);
            
            % sort the result
            [SampXAveAve, I] = sort(SampXAveAve);
            SampYAveAve = SampYAveAve(I);
            ShuffYAveAve = ShuffYAveAve(I);
            SampYAve = SampYAve(:,I);
            ShuffYAve = ShuffYAve(:,I);

            % combine the result
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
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
        SampYAveAveAllAve(iCond,:) = circ_mean_nan(SampYAveAveAll);
        SampYAveAveAllStd(iCond,:) = circ_std_nan(SampYAveAveAll);
        SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        SampYAveAllAve(iCond,:) = circ_mean_nan(SampYAveAll);
        SampYAveAllStd(iCond,:) = circ_std_nan(SampYAveAll);
        ShuffYAveAveAllAve(iCond,:) = circ_mean_nan(ShuffYAveAveAll);
        ShuffYAveAveAllStd(iCond,:) = circ_std_nan(ShuffYAveAveAll);
        ShuffYAveAveAllSE(iCond,:) = ShuffYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        ShuffYAveAllAve(iCond,:) = circ_mean_nan(ShuffYAveAll);
        ShuffYAveAllStd(iCond,:) = circ_std_nan(ShuffYAveAll);

        % use boundedline to plot which can also skip the nan point
        % result traces
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')
        % shuffle traces
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),ShuffYAveAveAllStd(iCond,:));
        set(hl,'color','k','LineStyle','--','LineWidth',1);
        set(hp,'FaceColor','k','FaceAlpha',0.3,'EdgeColor','none')

        % yline(0,'k:','LineWidth',1)
        % plot(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),'k--','LineWidth',1)
        % plot(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),'k--','LineWidth',1)
        % plot(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),'k--','LineWidth',1)

        % % plot the significance bar
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
        % %     SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        % % pVals{iCond} = F_BootSStat_OneSamp_pV6_CircMean(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_TwoSamp_pV8_pCorr(SampYAveAveAll, ShuffYAveAveAll);
        % % [pVals{iCond}, seeds{iCond}] = F_BootSStat_TwoSamp_pV5(SampYAveAveAll, ShuffYAveAveAll, SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:),ReTime);
        % % pVals{iCond} = F_BootSStat_TwoSamp_pV5(SampYAveAveAll, zeros(size(SampYAveAveAll)),...
        % %     SampYAveAveAllAve(iCond,:), zeros(size(SampYAveAveAllAve(iCond,:))),ReTime);
        % % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond},'BHFDR', true);
        % % pVals{iCond} = mafdr(pVals{iCond});
        % % [~,~,~,pVals{iCond}] = fdr_bh(pVals{iCond},0.05);
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,:), pVals{iCond}, 0.05, deg2rad(25));

        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondi{iCond}', ShuffYAveAveAllCondi{iCond}',...
            'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, deg2rad(25));
        
        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim(deg2rad([-30,30]))
        yticks(deg2rad(-30:15:30))
        yticklabels(-30:15:30)

        if iCond == 2
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Sacc End Direction Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        % 
        % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Perm_AllBoots{iCond} = p_values;
        % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Perm_Clust_AllBoots{iCond} = clusters;
    end
    
    % GroupData.AngErrTargSpdBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    % GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    % GroupData.AngErrTargSpdBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    % GroupData.AngErrTargSpdBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    % GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    % GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    % GroupData.AngErrTargSpdBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    % GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    % GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAllAve = SampYAveAllAve;
    % GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAllStd = SampYAveAllStd;
    % GroupData.AngErrTargSpdBootSDeStaCen.ShuffYAveAllAve = ShuffYAveAllAve;
    % GroupData.AngErrTargSpdBootSDeStaCen.ShuffYAveAllStd = ShuffYAveAllStd;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_seeds_BHfdr = seeds;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots = pVals;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_ttest_BHfdr = pVals;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_ttest_BHfdr_seeds = seeds;

%     GroupStatR.pVals_CombCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4. plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacEndErr_Targ_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = deg2rad([16.2, 17.1, 18]);

    pVals = GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Perm;
    clusters = GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Perm_Clust;
    SampYAveAveAllAve = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve;
    SampYAveAveAllStd = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllStd;
    SampXAveAveAllAve = GroupData.AngErrTargSpdBootSDeStaCen.SampXAveAveAllAve;
    SampYAveAveAllCondi = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllCondi;
    ShuffYAveAveAllCondi = GroupData.AngErrTargSpdBootSDeStaCen.ShuffYAveAveAllCondi;
    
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
    
        % % add the significance
        % pV = [pVals{iCond},pVals{iCond}(1)];
        % F_PolarPlotSigBar(TV, pV, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6]);
        F_PolarPlotSigBar_Cluster(clusters{iCond}, TV, pVals{iCond}, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6])
    end
    
    % plot the all spd average
    SampYAveAveAllCondiAllSpd = [SampYAveAveAllCondi{2}; SampYAveAveAllCondi{3}; SampYAveAveAllCondi{4}];
    ShuffYAveAveAllCondiAllSpd = [ShuffYAveAveAllCondi{2}; ShuffYAveAveAllCondi{3}; ShuffYAveAveAllCondi{4}];
    [clustersAllSpd, p_valuesAllSpd, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondiAllSpd', ShuffYAveAveAllCondiAllSpd',...
        'true', 0.05, 1000, 'true');
    F_PolarPlotSigBar_Cluster(clustersAllSpd, TV, p_valuesAllSpd, 0.05, deg2rad(19),'k');

    polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)
    
    hold off
    
    rlim(deg2rad([-18,19]));
    % rticks(deg2rad(-15:5:15))
    % rticklabels({'-15°','-10°','-5°','0°','5°','10°','15°'})
    rticks(deg2rad(-10:10:10))
    rticklabels({'-10°','0°','10°'})
% 
%     % title(CondICompName{iDir},'FontWeight','normal')
%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5. plot all the subjects data together with mean value across and sigbar, 0mean, CCW with flipped CW
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'SacAngErr_Targ_2E_XY_DeSta_BootS_Shuff_SigBar';
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        % for CCW
        SampXAveAveAll1 = GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllCondi{iCond};
        SampYAveAveAll1 = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond};
        ShuffYAveAveAll1 = GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi{iCond};

        % for CW
        SampXAveAveAll2 = GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllCondi{iCond+3};
        SampYAveAveAll2 = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi{iCond+3};
        ShuffYAveAveAll2 = GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi{iCond+3};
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
        SampYAveAveAllAve(iCond,:) = circ_mean_nan(SampYAveAveAll);
        SampYAveAveAllStd(iCond,:) = circ_std_nan(SampYAveAveAll);
        SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        ShuffYAveAveAllAve(iCond,:) = circ_mean_nan(ShuffYAveAveAll);
        ShuffYAveAveAllStd(iCond,:) = circ_std_nan(ShuffYAveAveAll);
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
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, deg2rad(25));
        
        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim(deg2rad([-30,30]))
        yticks(deg2rad(-30:15:30))
        yticklabels(-30:15:30)

        if iCond == 2
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Sacc End Direction Difference - Sta, deg')
        end

        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        GroupData.AngErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_Perm{iCond} = p_values;
        GroupData.AngErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_Perm_Clust{iCond} = clusters;
    end

    GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllCondi_CCW_fCW = SampXAveAveAllCondi;
    GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi_CCW_fCW = SampYAveAveAllCondi;
    GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi_CCW_fCW = ShuffYAveAveAllCondi;
    GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllAve_CCW_fCW = SampXAveAveAllAve;
    GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve_CCW_fCW = SampYAveAveAllAve;
    GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllStd_CCW_fCW = SampYAveAveAllStd;
    GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllSE_CCW_fCW = SampYAveAveAllSE;
    GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllAve_CCW_fCW = ShuffYAveAveAllAve;
    GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllStd_CCW_fCW = ShuffYAveAveAllStd;
    GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllSE_CCW_fCW = ShuffYAveAveAllSE;
    % GroupData.AngErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.AngErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.AngErrTargVelBootSDeStaCen.pVals_2Shuff_Boots = pVals;
    % GroupData.AngErrTargVelBootSDeStaCen.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.AngErrTargVelBootSDeStaCen.pVals_2Shuff_ttest_BHfdr = pVals;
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
    SaveName = 'SacAngErr_Targ_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = deg2rad([12.5, 13.5, 14.5]);


    pVals = GroupData.AngErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_Perm;
    clusters = GroupData.AngErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_Perm_Clust;
    SampYAveAveAllAve = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllAve_CCW_fCW;
    SampYAveAveAllStd = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllStd_CCW_fCW;
    SampXAveAveAllAve = GroupData.AngErrTargVelBootSDeStaCen.SampXAveAveAllAve_CCW_fCW;
    SampYAveAveAllCondi = GroupData.AngErrTargVelBootSDeStaCen.SampYAveAveAllCondi_CCW_fCW;
    ShuffYAveAveAllCondi = GroupData.AngErrTargVelBootSDeStaCen.ShuffYAveAveAllCondi_CCW_fCW;
    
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

    % % plot the all spd average
    % SampYAveAveAllCondiAllSpd = [SampYAveAveAllCondi{2}; SampYAveAveAllCondi{3}; SampYAveAveAllCondi{4}];
    % ShuffYAveAveAllCondiAllSpd = [ShuffYAveAveAllCondi{2}; ShuffYAveAveAllCondi{3}; ShuffYAveAveAllCondi{4}];
    % [clustersAllSpd, p_valuesAllSpd, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondiAllSpd', ShuffYAveAveAllCondiAllSpd',...
    %     'true', 0.05, 1000, 'true');
    % 
    % GroupData.AngErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_AllSpd_Perm = p_valuesAllSpd;
    % GroupData.AngErrTargVelBootSDeStaCen.pVals_CCW_flipCW_2Shuff_AllSpd_Perm_Clust = clustersAllSpd;

    F_PolarPlotSigBar_Cluster(clustersAllSpd, TV, p_valuesAllSpd, 0.05, deg2rad(15.5),'k');

    
    polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)

    rlim(deg2rad([-15,16]));
    % rticks(deg2rad(-15:5:15))
    % rticklabels({'-15°','-10°','-5°','0°','5°','10°','15°'})
    rticks(deg2rad(-10:10:10))
    rticklabels({'-10°','0°','10°'})
    
    hold off

    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 7. plot all the subjects data together with mean value across and sigbar, Combine CCW and CW 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacEndErr_Eye_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = []; ShuffYAveAveAllAve = [];
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    SampYAveAllCondi = cell(1,4);
    ShuffYAveAllCondi = cell(1,4);
    pVals = cell(1,4); seeds = cell(1,4);
    % pVals = GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr;
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = []; SampYAveAll = []; ShuffYAveAll = [];

        for iSubj = 1:SubjSize
            AngErrEyeVelBootS = DataAll1(iSubj).sbd.AngErrEyeVelBootS_DeSta_Cen_Comb;
            AngErrEyeVelShuff = DataAll1(iSubj).sbd.AngErrEyeVelShuff_DeSta_Cen_Comb;

            % SampXAve = SacEndErrAngBootS(iCond).SampXAve(:,1:end-1);
            SampYAve = AngErrEyeVelBootS(iCond).SampYAve(:,1:end-1);
            ShuffYAve = AngErrEyeVelShuff(iCond).ShuffYAve(:,1:end-1);

            % load the bootstrap result
            SampXAveAve = AngErrEyeVelBootS(iCond).SampXAveAve(:,1:end-1);
            SampYAveAve = AngErrEyeVelBootS(iCond).SampYAveAve(:,1:end-1);
            % load the shuff result for the future comparision
            ShuffYAveAve = AngErrEyeVelShuff(iCond).ShuffYAveAve(:,1:end-1);
            
            % sort the result
            [SampXAveAve, I] = sort(SampXAveAve);
            SampYAveAve = SampYAveAve(I);
            ShuffYAveAve = ShuffYAveAve(I);
            SampYAve = SampYAve(:,I);
            ShuffYAve = ShuffYAve(:,I);

            % combine the result
            SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
            SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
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
        SampYAveAveAllAve(iCond,:) = circ_mean_nan(SampYAveAveAll);
        SampYAveAveAllStd(iCond,:) = circ_std_nan(SampYAveAveAll);
        SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        SampYAveAllAve(iCond,:) = circ_mean_nan(SampYAveAll);
        SampYAveAllStd(iCond,:) = circ_std_nan(SampYAveAll);
        ShuffYAveAveAllAve(iCond,:) = circ_mean_nan(ShuffYAveAveAll);
        ShuffYAveAveAllStd(iCond,:) = circ_std_nan(ShuffYAveAveAll);
        ShuffYAveAveAllSE(iCond,:) = ShuffYAveAveAllStd(iCond,:)/sqrt(SubjSize);
        ShuffYAveAllAve(iCond,:) = circ_mean_nan(ShuffYAveAll);
        ShuffYAveAllStd(iCond,:) = circ_std_nan(ShuffYAveAll);

        % use boundedline to plot which can also skip the nan point
        % result traces
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')
        % shuffle traces
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),ShuffYAveAveAllAve(iCond,:),ShuffYAveAveAllStd(iCond,:));
        set(hl,'color','k','LineStyle','--','LineWidth',1);
        set(hp,'FaceColor','k','FaceAlpha',0.3,'EdgeColor','none')

        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondi{iCond}', ShuffYAveAveAllCondi{iCond}',...
            'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, deg2rad(25));
        
        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim(deg2rad([-30,30]))
        yticks(deg2rad(-30:15:30))
        yticklabels(-30:15:30)

        if iCond == 2
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('Sacc End Direction Difference - Sta, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        % 
        GroupData.AngErrEyeSpdBootSDeStaCen.pVals_2Shuff_Perm{iCond} = p_values;
        GroupData.AngErrEyeSpdBootSDeStaCen.pVals_2Shuff_Perm_Clust{iCond} = clusters;
    end
    
    % GroupData.AngErrEyeSpdBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    % GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    % GroupData.AngErrEyeSpdBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    % GroupData.AngErrEyeSpdBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    % GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    % GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    % GroupData.AngErrEyeSpdBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    % GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    % GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAllAve = SampYAveAllAve;
    % GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAllStd = SampYAveAllStd;
    % GroupData.AngErrEyeSpdBootSDeStaCen.ShuffYAveAllAve = ShuffYAveAllAve;
    % GroupData.AngErrEyeSpdBootSDeStaCen.ShuffYAveAllStd = ShuffYAveAllStd;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_seeds_BHfdr = seeds;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots = pVals;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_ttest_BHfdr = pVals;
    % GroupData.AngErrTargSpdBootSDeStaCen.pVals_2Shuff_ttest_BHfdr_seeds = seeds;

%     GroupStatR.pVals_CombCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 8. plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacEndErr_Eye_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    % RV = deg2rad([16.2, 17.1, 18]);
    RV = deg2rad([12.5, 13.5, 14.5]);

    pVals = GroupData.AngErrEyeSpdBootSDeStaCen.pVals_2Shuff_Perm;
    clusters = GroupData.AngErrEyeSpdBootSDeStaCen.pVals_2Shuff_Perm_Clust;
    SampYAveAveAllAve = GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllAve;
    SampYAveAveAllStd = GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllStd;
    SampXAveAveAllAve = GroupData.AngErrEyeSpdBootSDeStaCen.SampXAveAveAllAve;
    SampYAveAveAllCondi = GroupData.AngErrEyeSpdBootSDeStaCen.SampYAveAveAllCondi;
    ShuffYAveAveAllCondi = GroupData.AngErrEyeSpdBootSDeStaCen.ShuffYAveAveAllCondi;
    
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
    
        % % add the significance
        % pV = [pVals{iCond},pVals{iCond}(1)];
        % F_PolarPlotSigBar(TV, pV, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6]);
        F_PolarPlotSigBar_Cluster(clusters{iCond}, TV, pVals{iCond}, 0.05, RV(iCondi), [colorRGB(iCond,:),0.6])
    end
    
    % plot the all spd average
    SampYAveAveAllCondiAllSpd = [SampYAveAveAllCondi{2}; SampYAveAveAllCondi{3}; SampYAveAveAllCondi{4}];
    ShuffYAveAveAllCondiAllSpd = [ShuffYAveAveAllCondi{2}; ShuffYAveAveAllCondi{3}; ShuffYAveAveAllCondi{4}];
    [clustersAllSpd, p_valuesAllSpd, ~, ~ ] = permutest_omitNan(SampYAveAveAllCondiAllSpd', ShuffYAveAveAllCondiAllSpd',...
        'true', 0.05, 1000, 'true');
    F_PolarPlotSigBar_Cluster(clustersAllSpd, TV, p_valuesAllSpd, 0.05, deg2rad(15.5),'k');

    GroupData.AngErrEyeVelBootSDeStaCen.pVals_2Shuff_AllSpd_Perm = p_valuesAllSpd;
    GroupData.AngErrEyeVelBootSDeStaCen.pVals_2Shuff_AllSpd_Perm_Clust = clustersAllSpd;

    polarplot(0:0.01:2*pi,zeros(size(0:0.01:2*pi)),'LineStyle',':','Color','k','LineWidth',1.5)
    
    hold off
    
    % rlim(deg2rad([-18,20]));
    % % rticks(deg2rad(-15:5:15))
    % % rticklabels({'-15°','-10°','-5°','0°','5°','10°','15°'})
    % rticks(deg2rad(-10:10:10))
    % rticklabels({'-10°','0°','10°'})

    rlim(deg2rad([-15,16]));
    % rticks(deg2rad(-15:5:15))
    % rticklabels({'-15°','-10°','-5°','0°','5°','10°','15°'})
    rticks(deg2rad(-10:10:10))
    rticklabels({'-10°','0°','10°'})
% 
%     % title(CondICompName{iDir},'FontWeight','normal')
%     set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 7. Repeated measurement of Anova on testing the speed effect
Y1 = SampYAveAveAllAve(2,:);  
Y2 = SampYAveAveAllAve(3,:);  
Y3 = SampYAveAveAllAve(4,:);
T = table( (1:length(Y1))', Y1', Y2', Y3', 'VariableNames', {'Subject','Low','Medium','High'} );
Within = table({'Low';'Medium';'High'}, 'VariableNames', {'SpeedLevel'});
rm = fitrm(T, 'Low-High ~ 1', 'WithinDesign', Within);
% Anova
ANOVAresults = ranova(rm, 'WithinModel', 'SpeedLevel');
disp(ANOVAresults);

% Pairwise comparision
cmp = multcompare(rm, 'SpeedLevel', 'ComparisonType','bonferroni');
disp(cmp);
