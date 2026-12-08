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
%   Also have KLD stat ana
%   Also have upper and lower visual field difference
%   Add an important analysis where I rotate the target direction to 80ms
%   before saccade onset... see if the saccades are responding to target
%   direction 80ms before saccade onset, what will it looks like?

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



%% 1. plot the ending error distribution, ksdensity for each subject and then ave across
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'SacEndErr_KSDst_AllSubj';
    XGrid = linspace(-40,40,100);
    for iCond = CondIComp(1,1:end)
        nexttile;
        hold on
        density_matrix = nan(SubjSize,length(XGrid));
        dataSize = []; XVAll = [];
        for iSubj = 1:SubjSize
            datas1 = [];
            datas1 = find(([DataAll1(iSubj).sbd.TarDir] == iCond | [DataAll1(iSubj).sbd.TarDir] == CondIComp(2,iCond))...
                & ([DataAll1(iSubj).sbd.TrialStatus] == 1 |[DataAll1(iSubj).sbd.TrialStatus] == 5));
            XV = rad2deg(DataAll1(iSubj).sbd.SacEndErrAng2ESignDeStaCen2(datas1));
            
            % do the ksdensity
            f = ksdensity(XV,XGrid);
            density_matrix(iSubj, :) = f;
            plot(XGrid,f,'color',colorRGB1(iCond,:),'LineStyle','-','LineWidth',1.5)
            
            % put all data samples in one vector
            dataSize = [dataSize,length(datas1)*ones(1,length(datas1))];
            XVAll = [XVAll,XV];
        end
        dataSizeProb = dataSize./length(dataSize);
        AllDnstyWgt = ksdensity(XVAll,XGrid,'Weights',dataSizeProb);

        % find the max alldnstywght
        % [~,AllDnstyWgtx] = max(AllDnstyWgt);
        % xline(XGrid(AllDnstyWgtx),'k-','LineWidth',1.5)
        
        % calculate the weighted skewnewss
        % wsk = Wskewness(XVAll,dataSizeProb);
        wsk = skewness(XVAll);
        % plot the all density
        hl = plot(XGrid,AllDnstyWgt);
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',2);

        % plot the mean_density_mean
        xline(0,'k--','LineWidth',1.5)

        % print the skewness
        text(30,0.12,mat2str(wsk,3),'HorizontalAlignment','right','FontSize',16)

        
        xlim([-40,40])
        xticks(-40:20:40)
        ylim([0,0.15])
        hold off

        if iCond == 1
            xlabel('Saccade Ending Error, deg')
            ylabel('Density')
        end

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',16)
        hold off

    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end


%% 2. plot the kl-divergence in polar that target direction as theta axis
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    StepSZ = deg2rad(2); % the size of step
    % below is the parameter i've been using in my paper
    fSigma = 0.3;
    vfPDFSamples = 0:StepSZ:2*pi;
    % below is the patameter that I want to much with ARRE and DRRE
    % fSigma = 0.3;
    % vfPDFSamples = 0:StepSZ:2*pi;
    SaveName = [];
    SaveName = 'TarEnd_KLD_AllSubj';
    vfEstimateEyeEnd = cell(1,4);
    klDivgTarEnd = cell(1,4);
    for iCond = CondIComp(1,1:end)
        nexttile;
        density_matrix = nan(SubjSize,length(XGrid));
        dataSize = []; XVAll = [];
        for iSubj = 1:SubjSize
            datas1 = [];
            datas1 = find(([DataAll1(iSubj).sbd.TarDir] == iCond | [DataAll1(iSubj).sbd.TarDir] == CondIComp(2,iCond))...
                & ([DataAll1(iSubj).sbd.TrialStatus] == 1 |[DataAll1(iSubj).sbd.TrialStatus] == 5));
            
            TarEndTta = mod(DataAll1(iSubj).sbd.TarEnd2EAngWrapflip(datas1) + pi/2, pi*2);
            % estimate the ksd and kld
            vfEstimateEyeEnd{iCond}(iSubj,:) = circ_ksdensity(TarEndTta, vfPDFSamples, [0, 2*pi], fSigma);
            vfEstimate1 = vfEstimateEyeEnd{1}(iSubj,:);
            vfEstimate2 = vfEstimateEyeEnd{iCond}(iSubj,:);
            klDivgTarEnd{iCond}(iSubj,:) = circ_kldivergence(vfEstimate2,vfEstimate1,vfPDFSamples);
            % plot the polar plot
            polarplot(vfPDFSamples,klDivgTarEnd{iCond}(iSubj,:),'LineWidth',1,'Color',colorRGB1(iCond,:))
            hold on 
            % whats the best way to do here
        end
        klDivgEyeEndAve(iCond,:) = mean(klDivgTarEnd{iCond});
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:))

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',14)
        rlim([-0.15,0.3])

        hold off

    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% if I didn't filp the saccade end to get the kernel density
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    % StepSZ = deg2rad(2); % the size of step
    % fSigma = 0.3;
    vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
    SaveName = [];
    SaveName = 'SacEnd_KLD_AllSubj';
    vfEstimateEyeEnd = cell(1,7);
    klDivgEyeEnd = cell(1,7);

    for iCond = CondI
        nexttile;
        for iSubj = 1:SubjSize
            % SacEndTta = DataAll1(iSubj).sbd.SacEnd2E(3,datas1);
            vfEstimateEyeEnd{iCond}(iSubj,:) = DataAll1(iSubj).sbd.vfEstimateEyeEnd(iCond,:);
            vfEstimate1 = vfEstimateEyeEnd{1}(iSubj,:);
            vfEstimate2 = vfEstimateEyeEnd{iCond}(iSubj,:);

            klDivgEyeEnd{iCond}(iSubj,:) = circ_kldivergence(vfEstimate2,vfEstimate1,vfPDFSamples);
            DataAll1(iSubj).sbd.klDivgEyeEnd(iCond,:) = klDivgEyeEnd{iCond}(iSubj,:);

            % plot the polar plot
            polarplot(vfPDFSamples,klDivgEyeEnd{iCond}(iSubj,:),'LineWidth',1,'Color',colorRGB1(iCond,:))
            hold on 
            % whats the best way to do here
        end

        polarplot(vfPDFSamples,zeros(size(vfPDFSamples)),'k-','LineWidth',1.5)
        klDivgEyeEndAve(iCond,:) = mean(klDivgEyeEnd{iCond});
        klDivgEyeEndStd(iCond,:) = std(klDivgEyeEnd{iCond});
        klDivgEyeEndSE(iCond,:) = klDivgEyeEndStd(iCond,:)/sqrt(SubjSize);

        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:))
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) + klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) - klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');

        if iCond ~=1
            [clusters, p_values, ~, ~ ] = permutest_omitNan(klDivgEyeEnd{iCond}', klDivgEyeEnd{1}','true', 0.05, 1000, 'true');
            F_PolarPlotSigBar_Cluster(clusters, vfPDFSamples, p_values, 0.05, 0.33, [colorRGB(iCond,:),0.6])
            GroupData.klDivgEyeEndVel.pVals_2Shuff_Perm{iCond} = p_values;
            GroupData.klDivgEyeEndVel.pVals_2Shuff_Perm_Clust{iCond} = clusters;
        end

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',14)
        rlim([-0.15,0.35])

        hold off
    end
    GroupData.klDivgEyeEndVel.vfPDFSamples = vfPDFSamples;
    GroupData.klDivgEyeEndVel.vfEstimateEyeEnd = vfEstimateEyeEnd;
    GroupData.klDivgEyeEndVel.klDivgEyeEnd = klDivgEyeEnd;
    GroupData.klDivgEyeEndVel.klDivgEyeEndAve = klDivgEyeEndAve;
    GroupData.klDivgEyeEndVel.klDivgEyeEndSE = klDivgEyeEndSE;
    GroupData.klDivgEyeEndVel.klDivgEyeEndStd = klDivgEyeEndStd;

%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 3. plot the saccade end kernel density, Combine CCW and CW
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    StepSZ = deg2rad(2); % the size of step
    fSigma = 0.3;
    % vfPDFSamples = 0:StepSZ:2*pi;
    SaveName = [];
    SaveName = 'SacEnd_KLD_AllSubj';
    vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
    vfEstimateEyeEndComb = cell(1,4);
    klDivgEyeEndComb = cell(1,4);
    seeds = cell(1,4);
    for iCond = CondIComp(1,1:end)
        nexttile;
        for iSubj = 1:SubjSize
            datas1 = [];
            datas1 = find(([DataAll1(iSubj).sbd.TarDir] == iCond | [DataAll1(iSubj).sbd.TarDir] == CondIComp(2,iCond))...
                & ([DataAll1(iSubj).sbd.TrialStatus] == 1 |[DataAll1(iSubj).sbd.TrialStatus] == 5));
            SacEndTta = DataAll1(iSubj).sbd.SacEnd2EAngFlip(datas1);

            % estimate the ksd and kld
            vfEstimateEyeEndComb{iCond}(iSubj,:) = circ_ksdensity(SacEndTta, vfPDFSamples, [0, 2*pi], fSigma);
            vfEstimate1 = vfEstimateEyeEndComb{1}(iSubj,:);
            vfEstimate2 = vfEstimateEyeEndComb{iCond}(iSubj,:);
            klDivgEyeEndComb{iCond}(iSubj,:) = circ_kldivergence(vfEstimate2,vfEstimate1,vfPDFSamples);

            % % save the data
            DataAll1(iSubj).sbd.vfEstimateEyeEndComb(iCond,:) = vfEstimateEyeEndComb{iCond}(iSubj,:);
            DataAll1(iSubj).sbd.klDivgEyeEndComb(iCond,:) = klDivgEyeEndComb{iCond}(iSubj,:);

            % plot the polar plot
            polarplot(vfPDFSamples,klDivgEyeEndComb{iCond}(iSubj,:),'LineWidth',1,'Color',colorRGB1(iCond,:))
            hold on
            % whats the best way to do here
        end
        polarplot(vfPDFSamples,zeros(size(vfPDFSamples)),'k-','LineWidth',1.5)
        klDivgEyeEndAve(iCond,:) = mean(klDivgEyeEndComb{iCond});
        klDivgEyeEndStd(iCond,:) = std(klDivgEyeEndComb{iCond});
        klDivgEyeEndSE(iCond,:) = std(klDivgEyeEndComb{iCond})/sqrt(SubjSize);
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:))
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) + klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) - klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');

        % [pVals(iCond,:), seeds{iCond}] = F_BootSStat_TwoSamp_pV7(klDivgEyeEndComb{iCond}, klDivgEyeEndComb{1}, ...
        %     klDivgEyeEndAve(iCond,:), klDivgEyeEndAve(1,:), 1000);
        % % pVals(iCond,:) = F_BootSStat_TwoSamp_pV8_pCorr(klDivgEyeEndComb{iCond}, klDivgEyeEndComb{1});
        % pVals(iCond,:) = mafdr(pVals(iCond,:),'BHFDR','true');
        % F_PolarPlotSigBar(vfPDFSamples, pVals(iCond,:), 0.05, 0.33, [colorRGB(iCond,:),0.6]);

        if iCond ~=1
            [clusters, p_values, ~, ~ ] = permutest_omitNan(klDivgEyeEndComb{iCond}', klDivgEyeEndComb{1}',...
                'true', 0.05, 1000, 'true');
            F_PolarPlotSigBar_Cluster(clusters, vfPDFSamples, p_values, 0.05, 0.33, [colorRGB(iCond,:),0.6])
            GroupData.klDivgEyeEndSpd.pVals_2Shuff_Perm{iCond} = p_values;
            GroupData.klDivgEyeEndSpd.pVals_2Shuff_Perm_Clust{iCond} = clusters;
        end

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',14)
        rlim([-0.1,0.35])

        hold off
    end
    
    % GroupData.klDivgEyeEndSpd.vfPDFSamples = vfPDFSamples;
    % GroupData.klDivgEyeEndSpd.vfEstimateEyeEndComb = vfEstimateEyeEndComb;
    % GroupData.klDivgEyeEndSpd.klDivgEyeEndComb = klDivgEyeEndComb;
    % % GroupData.klDivgEyeEndSpd.klDivgEyeEndAve = klDivgEyeEndAve;
    % % GroupData.klDivgEyeEndSpd.klDivgEyeEndSE = klDivgEyeEndSE;
    % GroupData.klDivgEyeEndSpd.klDivgEyeEndStd = klDivgEyeEndStd;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_Boots = pVals;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_ttest_BHfdr = pVals;


%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 3.1 Save the all subjects data
vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
vfEstimateEyeEndComb = cell(1,4);
klDivgEyeEndComb = cell(1,4);
for iCond = CondIComp(1,1:end)
    for iSubj = 1:SubjSize
        sbd = DataAll1(iSubj).sbd;
        % estimate the ksd and kld
        vfEstimateEyeEndComb{iCond}(iSubj,:) = circ_ksdensity(SacEndTta, vfPDFSamples, [0, 2*pi], fSigma);
        vfEstimate1 = vfEstimateEyeEndComb{1}(iSubj,:);
        vfEstimate2 = vfEstimateEyeEndComb{iCond}(iSubj,:);
        klDivgEyeEndComb{iCond}(iSubj,:) = circ_kldivergence(vfEstimate2,vfEstimate1,vfPDFSamples);

        % % save the data
        DataAll1(iSubj).sbd.vfEstimateEyeEndComb(iCond,:) = vfEstimateEyeEndComb{iCond}(iSubj,:);
        DataAll1(iSubj).sbd.klDivgEyeEndComb(iCond,:) = klDivgEyeEndComb{iCond}(iSubj,:);

        % plot the polar plot
        polarplot(vfPDFSamples,klDivgEyeEndComb{iCond}(iSubj,:),'LineWidth',1,'Color',colorRGB1(iCond,:))
        hold on
        % whats the best way to do here
    end
end

%% 4 plot the result in one figure
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    % StepSZ = deg2rad(2); % the size of step
    % fSigma = 0.3;
    vfPDFSamples = GroupData.klDivgEyeEndSpd.vfPDFSamples;
    klDivgEyeEndAve = GroupData.klDivgEyeEndSpd.klDivgEyeEndAve;
    klDivgEyeEndStd = GroupData.klDivgEyeEndSpd.klDivgEyeEndStd;
    klDivgEyeEndComb = GroupData.klDivgEyeEndSpd.klDivgEyeEndComb;
    pVals_2Shuff_Perm = GroupData.klDivgEyeEndSpd.pVals_2Shuff_Perm;
    pVals_2Shuff_Perm_Clust = GroupData.klDivgEyeEndSpd.pVals_2Shuff_Perm_Clust;

    SaveName = [];
    SaveName = 'SacEnd_KLD_Comb_CompSpeed_AllSubj';
    RV = [0, 0.16, 0.17, 0.18];

    % plot the reference line
    polarplot(vfPDFSamples,zeros(size(vfPDFSamples)),'k:','LineWidth',1.5)
    hold on

    for iCond = CondIComp(1,2:end)
        % for iSubj = 1:SubjSize
        %     datas1 = [];
        %     datas1 = find(([DataAll1(iSubj).sbd.TarDir] == iCond | [DataAll1(iSubj).sbd.TarDir] == CondIComp(2,iCond))...
        %         & ([DataAll1(iSubj).sbd.TrialStatus] == 1 |[DataAll1(iSubj).sbd.TrialStatus] == 5));
        %     SacEndTta = DataAll1(iSubj).sbd.SacEnd2EAngFlip(datas1);
        %
        %     % estimate the ksd and kld
        %     vfEstimateTarEnd{iCond}(iSubj,:) = circ_ksdensity(SacEndTta, vfPDFSamples, [0, 2*pi], fSigma);
        %     vfEstimate1 = vfEstimateTarEnd{1}(iSubj,:);
        %     vfEstimate2 = vfEstimateTarEnd{iCond}(iSubj,:);
        %     klDivgTarEnd{iCond}(iSubj,:) = circ_kldivergence(vfEstimate2,vfEstimate1,vfPDFSamples);
        %     % plot the polar plot
        %     % whats the best way to do here
        % end
        % klDivgTarEndAve(iCond,:) = mean(klDivgTarEnd{iCond});
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:))
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) + klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) - klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');

        % % do the statistic test
        % pVals = F_BootSStat_OneSamp_pV6(klDivgEyeEndComb{iCond}, klDivgEyeEndAve(iCond,:), 1000);
        F_PolarPlotSigBar_Cluster(pVals_2Shuff_Perm_Clust{iCond}, vfPDFSamples, pVals_2Shuff_Perm{iCond},...
            0.05, RV(iCond), [colorRGB(iCond,:),0.6]);
    end
    % plot the all spd sig area
    klDivgAllspd = [klDivgEyeEndComb{2};klDivgEyeEndComb{3};klDivgEyeEndComb{4}];
    klDivgSta = zeros(size(klDivgAllspd));
    % klDivgAllspdAve = mean(klDivgAllspd,'omitmissing');
    % klDivgAllspdStd = std(klDivgAllspd,'omitmissing');

    % polarplot(vfPDFSamples,klDivgAllspdAve,'LineWidth',1.5,'Color','k')
    % polarplot(vfPDFSamples,klDivgAllspdAve + klDivgAllspdStd,'LineWidth',1.5,'Color','k','LineStyle','--');
    % polarplot(vfPDFSamples,klDivgAllspdAve - klDivgAllspdStd,'LineWidth',1.5,'Color','k','LineStyle','--');

    [clusters, p_values, ~, ~ ] = permutest_omitNan(klDivgAllspd',klDivgSta','true', 0.05, 10000, 'true');
    F_PolarPlotSigBar_Cluster(clusters, vfPDFSamples, p_values, 0.05, 0.19, 'k')

    hold off
    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)
    rlim([-0.1,0.2])
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4.1 Compare the difference across speeds
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    % StepSZ = deg2rad(2); % the size of step
    % fSigma = 0.3;
    vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
    klDivgEyeEndAve = GroupData.klDivgEyeEndSpd.klDivgEyeEndAve;
    klDivgEyeEndStd = GroupData.klDivgEyeEndSpd.klDivgEyeEndSE*sqrt(SubjSize);
    klDivgEyeEndAll = cell(1,4);
    SaveName = 'SacEnd_KLD_Comb_CompSpeed_AllSubj';
    RV = [0, 0.16, 0.17, 0.18];

    % plot the reference line
    polarplot(vfPDFSamples,zeros(size(vfPDFSamples)),'k:','LineWidth',1.5)
    hold on

    for iCond = CondIComp(1,2:end)
        for iSubj = 1:SubjSize
            klDivgEyeEndAll{iCond}(iSubj,:) = DataAll1(iSubj).sbd.klDivgEyeEndComb(iCond,:);
        end
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:))
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) + klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) - klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
    end

    % compare between speed
    % compare 15 & 30
    [clusters15to30, p_values15to30, ~, ~ ] = permutest_omitNan(klDivgEyeEndAll{2}',klDivgEyeEndAll{3}','true', 0.05, 1000, 'true');
    % compare 30 & 45
    [clusters30to45, p_values30to45, ~, ~ ] = permutest_omitNan(klDivgEyeEndAll{4}',klDivgEyeEndAll{3}','true', 0.05, 1000, 'true');
    % compare 15 & 45
    [clusters15to45, p_values15to45, ~, ~ ] = permutest_omitNan(klDivgEyeEndAll{2}',klDivgEyeEndAll{4}','true', 0.05, 1000, 'true');

    F_PolarPlotSigBar_Cluster(clusters15to30, vfPDFSamples, p_values15to30, 0.05, RV(2), [0,0,0,0.6]);
    F_PolarPlotSigBar_Cluster(clusters30to45, vfPDFSamples, p_values30to45, 0.05, RV(3), [0,0,0,0.6]);
    F_PolarPlotSigBar_Cluster(clusters15to45, vfPDFSamples, p_values15to45, 0.05, RV(4), [0,0,0,0.6]);

    % plot the all spd sig area
    klDivgAllspd = [klDivgEyeEndAll{2};klDivgEyeEndAll{3};klDivgEyeEndAll{4}];
    klDivgSta = zeros(size(klDivgAllspd));

    [clustersAllSpd, p_valuesAllSpd, ~, ~ ] = permutest_omitNan(klDivgAllspd',klDivgSta','true', 0.05, 1000, 'true');
    F_PolarPlotSigBar_Cluster(clustersAllSpd, vfPDFSamples, p_valuesAllSpd, 0.05, 0.19, 'k')

    hold off
    
    GroupData.klDivgEyeEndSpd.vfPDFSamples = vfPDFSamples;
    GroupData.klDivgEyeEndSpd.klDivgTarEndAll = klDivgEyeEndAll;
    GroupData.klDivgEyeEndSpd.clusters15to30 = clusters15to30;
    GroupData.klDivgEyeEndSpd.p_values15to30 = p_values15to30;
    GroupData.klDivgEyeEndSpd.clusters30to45 = clusters30to45;
    GroupData.klDivgEyeEndSpd.p_values30to45 = p_values30to45;
    GroupData.klDivgEyeEndSpd.clusters15to45 = clusters15to45;
    GroupData.klDivgEyeEndSpd.p_values15to45 = p_values15to45;
    GroupData.klDivgEyeEndSpd.clustersAllSpd = clustersAllSpd;
    GroupData.klDivgEyeEndSpd.p_valuesAllSpd = p_valuesAllSpd;

    title(LegText{iCond},'FontWeight','normal')
    set(gca,'FontSize',16)
    rlim([-0.1,0.2])
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5 get the target direction at go cue density
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    % StepSZ = deg2rad(2); % the size of step
    % fSigma = 0.3;
    vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
    SaveName = [];
    SaveName = 'SacEnd_KLD_AllSubj';
    vfEstimateTarGoc = cell(1,7);
    klDivgTarGoc = cell(1,7);

    % calculate the base line circular kernel density
    vfEstimateBase = ones(size(vfPDFSamples));
    vfEstimateBase = vfEstimateBase/trapz(vfPDFSamples,vfEstimateBase);
    vfEstimateBaseAll = repmat(vfEstimateBase,SubjSize,1);


    for iCond = CondI
        nexttile;
        for iSubj = 1:SubjSize
            % SacEndTta = DataAll1(iSubj).sbd.SacEnd2E(3,datas1);
            vfEstimateTarGoc{iCond}(iSubj,:) = DataAll1(iSubj).sbd.vfEstimateTar(iCond,:);

            % plot the polar plot
            polarplot(vfPDFSamples,vfEstimateTarGoc{iCond}(iSubj,:),'LineWidth',1,'Color',colorRGB1(iCond,:))
            hold on 
            % whats the best way to do here
        end

        vfEstimateTarGocAve(iCond,:) = mean(vfEstimateTarGoc{iCond});
        vfEstimateTarGocStd(iCond,:) = std(vfEstimateTarGoc{iCond});
        vfEstimateTarGocSE(iCond,:) = vfEstimateTarGocStd(iCond,:)/sqrt(SubjSize);

        polarplot(vfPDFSamples,vfEstimateBase,'k-','LineWidth',1.5)
        polarplot(vfPDFSamples,vfEstimateTarGocAve(iCond,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:))
        polarplot(vfPDFSamples,vfEstimateTarGocAve(iCond,:) + vfEstimateTarGocStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
        polarplot(vfPDFSamples,vfEstimateTarGocAve(iCond,:) - vfEstimateTarGocStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
            
        [clusters, p_values, ~, ~ ] = permutest_omitNan(vfEstimateTarGoc{iCond}', vfEstimateBaseAll','true', 0.05, 1000, 'true');
        F_PolarPlotSigBar_Cluster(clusters, vfPDFSamples, p_values, 0.05, 0.33, [colorRGB(iCond,:),0.6])
        GroupData.klDivgEyeEndVel.pVals_2Shuff_Perm_TargGoc{iCond} = p_values;
        GroupData.klDivgEyeEndVel.pVals_2Shuff_Perm_Clust_TargGoc{iCond} = clusters;

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',14)
        rlim([0,0.4])

        hold off
    end
    % GroupData.klDivgEyeEndVel.vfPDFSamples = vfPDFSamples;
    % GroupData.klDivgEyeEndVel.vfEstimateEyeEnd = vfEstimateTarGoc;
    % GroupData.klDivgEyeEndVel.klDivgEyeEnd = klDivgTarGoc;
    % GroupData.klDivgEyeEndVel.klDivgEyeEndAve = vfEstimateTarGocAve;
    % GroupData.klDivgEyeEndVel.klDivgEyeEndSE = vfEstimateTarGocSE;
    % GroupData.klDivgEyeEndVel.klDivgEyeEndStd = vfEstimateTarGocStd;

    GroupData.klDivgEyeEndVel.vfEstimateTarGoc = vfEstimateTarGoc;
    GroupData.klDivgEyeEndVel.vfEstimateTarGocAve = vfEstimateTarGocAve;
    GroupData.klDivgEyeEndVel.vfEstimateTarGocStd = vfEstimateTarGocStd;
    GroupData.klDivgEyeEndVel.vfEstimateTarGocSE = vfEstimateTarGocSE;
    GroupData.klDivgEyeEndVel.vfEstimateBase = vfEstimateBase;
    

%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 6 t test between upper and lower visual field in KL Divergence
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    % vfPDFSamples = GroupData.klDivgEyeEndSpd.vfPDFSamples;
    vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
    klDivgEyeEndAve = GroupData.klDivgEyeEndSpd.klDivgEyeEndAve;
    % upper and lower visual field
    klDivgEyeEnd15_u_l = [abs(klDivgEyeEndAve(2,vfPDFSamples<pi))', abs(klDivgEyeEndAve(2,vfPDFSamples>pi))'];
    klDivgEyeEnd30_u_l = [abs(klDivgEyeEndAve(3,vfPDFSamples<pi))', abs(klDivgEyeEndAve(3,vfPDFSamples>pi))'];
    klDivgEyeEnd45_u_l = [abs(klDivgEyeEndAve(4,vfPDFSamples<pi))', abs(klDivgEyeEndAve(4,vfPDFSamples>pi))'];
    klDivgEyeEndAll_u_l = [klDivgEyeEnd15_u_l;klDivgEyeEnd30_u_l;klDivgEyeEnd45_u_l];

    [h1,p1,ci1,stats1] = ttest2(klDivgEyeEnd15_u_l(:,1)',klDivgEyeEnd15_u_l(:,2)');
    [h2,p2,ci2,stats2] = ttest2(klDivgEyeEnd30_u_l(:,1)',klDivgEyeEnd30_u_l(:,2)');
    [h3,p3,ci3,stats3] = ttest2(klDivgEyeEnd45_u_l(:,1)',klDivgEyeEnd45_u_l(:,2)');
    
    GroupData.klDivgEyeEndSpd.ttest_u_l_15 = {h1,p1,ci1,stats1};
    GroupData.klDivgEyeEndSpd.ttest_u_l_30 = {h2,p2,ci2,stats2};
    GroupData.klDivgEyeEndSpd.ttest_u_l_45 = {h3,p3,ci3,stats3};
% end

%% 7 t test between upper and lower visual field in ARRE
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    % vfPDFSamples = GroupData.klDivgEyeEndSpd.vfPDFSamples;
    SampXAveAveAllAve = GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllAve(2,:);
    SampXAveAveAllAve = wrapTo2Pi(SampXAveAveAllAve+pi/2);
    [SampXAveAveAllAve,I] = sort(SampXAveAveAllAve);
    % sbd.TarEnd2EAngWrap = mod(wrapTo2Pi(sbd.TarEnd2E(3,:))-pi/2,pi*2); %rotate the zero to vertical up
    SampYAveAveAllAve = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve(:,I);
    % upper and lower visual field
    ARRE15_u_l = [abs(SampYAveAveAllAve(2,SampXAveAveAllAve<pi))', abs(SampYAveAveAllAve(2,SampXAveAveAllAve>pi))'];
    ARRE30_u_l = [abs(SampYAveAveAllAve(3,SampXAveAveAllAve<pi))', abs(SampYAveAveAllAve(3,SampXAveAveAllAve>pi))'];
    ARRE45_u_l = [abs(SampYAveAveAllAve(4,SampXAveAveAllAve<pi))', abs(SampYAveAveAllAve(4,SampXAveAveAllAve>pi))'];
    ARREAll_u_l = [ARRE15_u_l;ARRE30_u_l;ARRE45_u_l];

    [h1,p1,ci1,stats1] = ttest2(ARRE15_u_l(:,1)',ARRE15_u_l(:,2)','Tail','left');
    [h2,p2,ci2,stats2] = ttest2(ARRE30_u_l(:,1)',ARRE30_u_l(:,2)','Tail','left');
    [h3,p3,ci3,stats3] = ttest2(ARRE45_u_l(:,1)',ARRE45_u_l(:,2)','Tail','left');
    
    GroupData.AmpErrTargSpdBootSDeStaCen.ttest_u_l_15 = {h1,p1,ci1,stats1};
    GroupData.AmpErrTargSpdBootSDeStaCen.ttest_u_l_30 = {h2,p2,ci2,stats2};
    GroupData.AmpErrTargSpdBootSDeStaCen.ttest_u_l_45 = {h3,p3,ci3,stats3};
% end

%% 7 t test between upper and lower visual field in ARRE
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    % vfPDFSamples = GroupData.klDivgEyeEndSpd.vfPDFSamples;
    SampXAveAveAllAve = GroupData.AngErrTargSpdBootSDeStaCen.SampXAveAveAllAve(2,:);
    SampXAveAveAllAve = wrapTo2Pi(SampXAveAveAllAve+pi/2);
    [SampXAveAveAllAve,I] = sort(SampXAveAveAllAve);
    % sbd.TarEnd2EAngWrap = mod(wrapTo2Pi(sbd.TarEnd2E(3,:))-pi/2,pi*2); %rotate the zero to vertical up
    SampYAveAveAllAve = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve(:,I);
    % upper and lower visual field
    DRRE15_u_l = [abs(SampYAveAveAllAve(2,SampXAveAveAllAve<pi))', abs(SampYAveAveAllAve(2,SampXAveAveAllAve>pi))'];
    DRRE30_u_l = [abs(SampYAveAveAllAve(3,SampXAveAveAllAve<pi))', abs(SampYAveAveAllAve(3,SampXAveAveAllAve>pi))'];
    DRRE45_u_l = [abs(SampYAveAveAllAve(4,SampXAveAveAllAve<pi))', abs(SampYAveAveAllAve(4,SampXAveAveAllAve>pi))'];
    DRREAll_u_l = [DRRE15_u_l;DRRE30_u_l;DRRE45_u_l];

    [h1,p1,ci1,stats1] = ttest2(DRRE15_u_l(:,1)',DRRE15_u_l(:,2)','Tail','left')
    [h2,p2,ci2,stats2] = ttest2(DRRE30_u_l(:,1)',DRRE30_u_l(:,2)','Tail','left')
    [h3,p3,ci3,stats3] = ttest2(DRRE45_u_l(:,1)',DRRE45_u_l(:,2)','Tail','left')
    
    GroupData.AngErrTargSpdBootSDeStaCen.ttest_u_l_15 = {h1,p1,ci1,stats1};
    GroupData.AngErrTargSpdBootSDeStaCen.ttest_u_l_30 = {h2,p2,ci2,stats2};
    GroupData.AngErrTargSpdBootSDeStaCen.ttest_u_l_45 = {h3,p3,ci3,stats3};
% end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% an important analysis on if saccades are responding to target direction
% 80ms before saccade onset

%% use PCA to find the tilting direction
vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
densityPCA = cell(1,4);
for iCond = CondIComp(1,2:end)
    klDivgEyeEndAve = GroupData.klDivgEyeEndSpd.klDivgEyeEndAve(iCond,:);
    [x,y] = pol2cart(vfPDFSamples,klDivgEyeEndAve);
    X = [x(:),y(:)];
    [coeff, ~, latent] = pca(X);
    v1 = coeff(:, 1);
    tilt_angle_deg = atan2d(v1(2), v1(1));
    % Normalize angle to [0, 300) range
    if tilt_angle_deg < 0
        tilt_angle_deg = tilt_angle_deg + 360;
    end
    densityPCA{iCond} = {coeff,latent,tilt_angle_deg};

end

%% use fit ellipse to find the tilting direction

vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
densityEllipse1 = cell(1,4);
for iCond = CondIComp(1,2:end)
    klDivgEyeEndAve = GroupData.klDivgEyeEndSpd.klDivgEyeEndAve(iCond,:)+0.1;
    [x,y] = pol2cart(vfPDFSamples,klDivgEyeEndAve);
    subplot(2,2,iCond)
    ellipse_t = F_FitEllipse( x,y,1);
    densityEllipse1{iCond} = ellipse_t;
    hold on
    plot(x,y)
    xlim([-0.3,0.3])
    ylim([-0.3,0.3])
end
GroupData.densityEllipse1 = densityEllipse1;

%% find the mean saccade duration
SaccDurAll = cell(1,4);
for iCond = CondIComp(1,1:end)
    SaccDur = [];
    for iSubj = 1:SubjSize
        sbd = [];
        sbd = DataAll1(iSubj).sbd;
        datas1 = find(([sbd.TarDir] == iCond|[sbd.TarDir] == CondIComp(2,iCond)) ...
                & ([sbd.TrialStatus] == 1 | [sbd.TrialStatus] == 5));
        SaccDur = [SaccDur,sbd.SacDurGoc1(datas1)];
    end
    SaccDurAll{iCond} = SaccDur;
end

%% 3. plot the saccade end kernel density, Combine CCW and CW
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    StepSZ = deg2rad(2); % the size of step
    fSigma = 0.3;
    % vfPDFSamples = 0:StepSZ:2*pi;
    SaveName = [];
    SaveName = 'SacEnd_KLD_80msBeforeSaccOn_AllSubj';
    vfPDFSamples = DataAll1(1).sbd.vfPDFSamples;
    % replot the vfEstimate Eye End Comb as if the saccades are responding
    % to the target direction 80ms before saccade on
    TarSpeed = [0,1.884955592153876,3.752457891787808,5.637413483941685];
    for iSubj = 1:SubjSize
        sbd = [];
        sbd = DataAll1(iSubj).sbd;
        vfEstimateEyeEndComb_80ms = zeros(length(CondIComp),length(vfPDFSamples));
        klDivgEyeEndComb_80ms = zeros(size(vfEstimateEyeEndComb_80ms));
        for iCond = CondIComp(1,1:end)
            datas1 = find(([sbd.TarDir] == iCond|[sbd.TarDir] == CondIComp(2,iCond)) ...
                & ([sbd.TrialStatus] == 1 | [sbd.TrialStatus] == 5));
            EyeEndTta = zeros(size(datas1));
            EyeEndTta = wrapTo2Pi(sbd.SacEnd2EAngFlip(datas1));
            SaccDur = sbd.SacDurGoc1(datas1);
            % calculate the direction distance target goes during saccade
            % duration and 80ms before saccade onset
            DirDist = (SaccDur+50)/1000*TarSpeed(iCond);
            EyeEndTta_80ms = wrapTo2Pi(EyeEndTta - DirDist);
            vfEstimateEyeEndComb_80ms(iCond,:) = circ_ksdensity(EyeEndTta_80ms, vfPDFSamples, [0, 2*pi], fSigma);
            vfEstimate1 = vfEstimateEyeEndComb_80ms(1,:);
            vfEstimate2 = vfEstimateEyeEndComb_80ms(iCond,:);
            klDivgEyeEndComb_80ms(iCond,:) = circ_kldivergence(vfEstimate2,vfEstimate1,vfPDFSamples);
        end
        DataAll1(iSubj).sbd.vfEstimateEyeEndComb_80ms = vfEstimateEyeEndComb_80ms;
        DataAll1(iSubj).sbd.klDivgEyeEndComb_80ms = klDivgEyeEndComb_80ms;
    end

    vfEstimateEyeEndComb_80ms = cell(1,4);
    klDivgEyeEndComb_80ms = cell(1,4);
    seeds = cell(1,4);
    for iCond = CondIComp(1,1:end)
        nexttile;
        for iSubj = 1:SubjSize
            % load the data
            vfEstimateEyeEndComb_80ms{iCond}(iSubj,:) = DataAll1(iSubj).sbd.vfEstimateEyeEndComb_80ms(iCond,:);
            klDivgEyeEndComb_80ms{iCond}(iSubj,:) = DataAll1(iSubj).sbd.klDivgEyeEndComb_80ms(iCond,:);

            % plot the polar plot
            polarplot(vfPDFSamples,klDivgEyeEndComb_80ms{iCond}(iSubj,:),'LineWidth',1,'Color',colorRGB1(iCond,:))
            hold on
            % whats the best way to do here
        end
        polarplot(vfPDFSamples,zeros(size(vfPDFSamples)),'k-','LineWidth',1.5)
        klDivgEyeEndAve(iCond,:) = mean(klDivgEyeEndComb_80ms{iCond});
        klDivgEyeEndStd(iCond,:) = std(klDivgEyeEndComb_80ms{iCond});
        klDivgEyeEndSE(iCond,:) = std(klDivgEyeEndComb_80ms{iCond})/sqrt(SubjSize);
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:),'LineWidth',1.5,'Color',colorRGB2(iCond,:))
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) + klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');
        polarplot(vfPDFSamples,klDivgEyeEndAve(iCond,:) - klDivgEyeEndStd(iCond,:),'LineWidth',1.5,'Color',colorRGB(iCond,:),'LineStyle','--');

        % [pVals(iCond,:), seeds{iCond}] = F_BootSStat_TwoSamp_pV7(klDivgEyeEndComb{iCond}, klDivgEyeEndComb{1}, ...
        %     klDivgEyeEndAve(iCond,:), klDivgEyeEndAve(1,:), 1000);
        % % pVals(iCond,:) = F_BootSStat_TwoSamp_pV8_pCorr(klDivgEyeEndComb{iCond}, klDivgEyeEndComb{1});
        % pVals(iCond,:) = mafdr(pVals(iCond,:),'BHFDR','true');
        % F_PolarPlotSigBar(vfPDFSamples, pVals(iCond,:), 0.05, 0.33, [colorRGB(iCond,:),0.6]);

        if iCond ~=1
            [clusters, p_values, ~, ~ ] = permutest_omitNan(klDivgEyeEndComb_80ms{iCond}', klDivgEyeEndComb_80ms{1}',...
                'true', 0.05, 1000, 'true');
            F_PolarPlotSigBar_Cluster(clusters, vfPDFSamples, p_values, 0.05, 0.33, [colorRGB(iCond,:),0.6])
            GroupData.klDivgEyeEndSpd.pVals_2Shuff_Perm{iCond} = p_values;
            GroupData.klDivgEyeEndSpd.pVals_2Shuff_Perm_Clust{iCond} = clusters;
        end

        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',14)
        rlim([-0.1,0.35])

        hold off
    end
    
    % GroupData.klDivgEyeEndSpd.vfPDFSamples = vfPDFSamples;
    % GroupData.klDivgEyeEndSpd.vfEstimateEyeEndComb = vfEstimateEyeEndComb;
    % GroupData.klDivgEyeEndSpd.klDivgEyeEndComb = klDivgEyeEndComb;
    % % GroupData.klDivgEyeEndSpd.klDivgEyeEndAve = klDivgEyeEndAve;
    % % GroupData.klDivgEyeEndSpd.klDivgEyeEndSE = klDivgEyeEndSE;
    % GroupData.klDivgEyeEndSpd.klDivgEyeEndStd = klDivgEyeEndStd;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_Boots_BHfdr = pVals;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_Boots_BHfdr_seeds = seeds;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_Boots = pVals;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_Boots_seeds = seeds;
    % GroupData.klDivgEyeEndSpd.pVals_2Shuff_ttest_BHfdr = pVals;


%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% plot the ARRE and DRRE in polar plot with the tilting of saccade density
% here I plot the ARRE first
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
% -100, -80, -60, -40, -20, 0, Sacc Off
iTime = 1;
% remember to add the para for different variables
MarkType = {'o','+','*','.','x','|','square','diamond','^','pentagram','hexagram','v','_'};
ylimRTOri = [50, 450]; ylimRTdeMean = [-200, 200]; ylimRTdeMeanCen = [-100, 100]; ylimRTdeMeanCenComp = [-200,100];
ylimCurOri = [-1, 1];
ylimAmpErrOri = [-5, 5]; ylimAmpErrdeMean = [-5, 5]; ylimAmpErrdeMeanCen = [-2,2]; ylimAmpErrdeMeanCenComp = [-4,2];
ylimAngErrOri = deg2rad([-50,50]); ylimAngErrdeMean = deg2rad([-50,50]);
ylimAngErrdeMeanCen = deg2rad([-30,30]); ylimAngErrdeMeanCenComp = deg2rad([-30,60]);

    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);

    densityEllipse1 = GroupData.densityEllipse1;

    subplot(1,2,1)
    polarplot(0:pi/20:pi*2,zeros(size(0:pi/20:pi*2)),'k','LineWidth',1);
    hold on

    for iCond = 2:4
        ARREX = GroupData.AmpErrTargSpdBootSDeStaCen.SampXAveAveAllAve(iCond,:);
        ARREY = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,:);
        ARREstd = GroupData.AmpErrTargSpdBootSDeStaCen.SampYAveAveAllStd(iCond,:);

        % tilt the axis
        tiltPhi = -densityEllipse1{iCond}.phi;
        % rotate the axis first to start from 0 and then tilt the axis
        ARREX = wrapTo2Pi(ARREX+pi/2-tiltPhi);
        [ARREX,idx] = sort(ARREX);
        ARREY = ARREY(idx);
        ARREstd = ARREstd(idx);

        ARREX = [ARREX,ARREX(1)]; ARREY = [ARREY,ARREY(1)]; ARREstd = [ARREstd,ARREstd(1)];

        polarplot(ARREX,ARREY,'LineWidth',1.5,'Color',colorRGB(iCond,:))
       
        polarplot(ARREX,ARREY+ARREstd,'LineWidth',1,'Color',colorRGB1(iCond,:),'LineStyle','--');
        polarplot(ARREX,ARREY-ARREstd,'LineWidth',1,'Color',colorRGB1(iCond,:),'LineStyle','--');

        
        
        rlim([-1.5,1.5])
    end
    title('ARRE')

    hold off

   

    subplot(1,2,2)
    polarplot(0:pi/20:pi*2,zeros(size(0:pi/20:pi*2)),'k','LineWidth',1);
    hold on

    for iCond = 2:4
        % take the theta and R
        DRRET = GroupData.AngErrTargSpdBootSDeStaCen.SampXAveAveAllAve(iCond,:);
        DRRER = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllAve(iCond,:);
        DRRERstd = GroupData.AngErrTargSpdBootSDeStaCen.SampYAveAveAllStd(iCond,:);

        % % transfer to X and Y
        % [DRREX,DRREY] = pol2cart(DRRET, DRRER);
        % [~,DRREYstd] = pol2cart(DRRET,DRRERstd);
        % 
        % DRREX = DRREX + densityEllipse{iCond}.X0_in;
        % DRREY = DRREY + densityEllipse{iCond}.Y0_in;
        % DRREYstd = DRREYstd + densityEllipse{iCond}.Y0_in;
        % 
        % % transferback to R and T
        % [DRRET,DRRER] = cart2pol(DRREX, DRREY);
        % [~,DRRERstd] = cart2pol(DRREX,DRREYstd);

        % tilt the axis
        tiltPhi = -densityEllipse1{iCond}.phi;
        % rotate the axis first to start from 0 and then tilt the axis
        DRRET = wrapTo2Pi(DRRET+pi/2-tiltPhi);
        [DRRET,idx] = sort(DRRET);
        DRRER = DRRER(idx);
        DRRERstd = DRRERstd(idx);



        DRRET = [DRRET,DRRET(1)]; DRRER = [DRRER,DRRER(1)]; DRRERstd = [DRRERstd,DRRERstd(1)];

        polarplot(DRRET,DRRER,'LineWidth',1.5,'Color',colorRGB(iCond,:))
        hold on
        polarplot(DRRET,DRRER+DRRERstd,'LineWidth',1,'Color',colorRGB1(iCond,:),'LineStyle','--');
        polarplot(DRRET,DRRER-DRRERstd,'LineWidth',1,'Color',colorRGB1(iCond,:),'LineStyle','--');
        
        rlim(deg2rad([-20,20]))
    end
    title('DRRE')

    hold off
% end

