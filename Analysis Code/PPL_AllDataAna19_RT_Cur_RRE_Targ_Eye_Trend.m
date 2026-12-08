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
% Adjusted on Apr 28, 2026
%   Plot the RT and Cur as a function of target and eye location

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

% global colorRGB colorRGB1 colorRGB2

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

%%%%%%%%%%%% I didn't flip the sign for the curvature in combination!!!%%%%%%%%%

%% 0. Target location, Cur, Bootstrap, Zero mean, no de-stationary trend
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'Cur_Targ_2E_XY_BootS_Shuff_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,7); 
    SampYAveAveAllCondi = cell(1,7);
    ShuffYAveAveAllCondi = cell(1,7);
    pVals = cell(1,7);
    ReTime = 1000;
    for iCond = CondI
        nexttile;
        if iCond == 5
            set(gca, 'Visible', 'off'); % This hides the (2,1) tile
            nexttile; % This creates the (2,1) tile
        end
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];

        for iSubj = 1:SubjSize
            CurTargVelBootS = DataAll1(iSubj).sbd.CurTargVelBootS;
            CurTargVelShuff = DataAll1(iSubj).sbd.CurTargVelShuff;

            % load the bootstrap result
            SampXAveAve = CurTargVelBootS(iCond).SampXAveAve;
            SampYAveAve = CurTargVelBootS(iCond).SampYAveAve;
            % load the shuff result for the future comparision
            ShuffYAveAve = CurTargVelShuff(iCond).ShuffYAveAve;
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
        % pVals = GroupStatR.pVals_Cur_AllCondi;
        pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond});
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, pi/20);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-pi/18, pi/18])
        yticks([-pi/18, -pi/36, 0, pi/36, pi/18])
        yticklabels(rad2deg([-pi/18, -pi/36, 0, pi/36, pi/18]))

        if iCond == 1
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Orginal Cur, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    GroupStatR.pVals_Cur_Orginal_AllCondi = pVals;
    % saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 0. Compare moving conditons to stationary, as a function of target location
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'Cur_Targ_2E_XY_Mov2Sta';
    sigbarY = [0.13, 0.13+0.01, 0.13+0.02, 0.13+0.03];

    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = 0;
        hl = [];
        hold on
        for iCond = CondIComp(iDir,1:end)
            [~, I] = sort(SampXAveAveAllAve(iCond,:));
            % use boundedline to plot which can also skip the nan point
            [hl{iCond},hp] = boundedline(SampXAveAveAllAve(iCond,I),SampYAveAveAllAve(iCond,I),SampYAveAveAllSE(iCond,I));
            set(hl{iCond},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
            set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')
            
            iCondi = iCondi+1;
            % add the significance
            F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, sigbarY(iCondi));
        end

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

        if iDir == 1
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Orginal Cur, deg')
            legend([hl{1},hl{2},hl{3},hl{4}],SpdName,'FontSize',17,'Box','off','Location','southeast')
        end
        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 0. Cur Compare CCW to CW, as a function of target location
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'Cur_Targ_2E_XY_CCW2CW';
    sigbarY = [0.1, 0.1+0.01, 0.1+0.02, 0.1+0.03];
    iCondi = 0;
    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hold on
        % plot CCW first
        [~, I] = sort(SampXAveAveAllAve(CondIComp(1,iCond),:));
        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(SampXAveAveAllAve(CondIComp(1,iCond),I),SampYAveAveAllAve(CondIComp(1,iCond),I),SampYAveAveAllSE(CondIComp(1,iCond),I));
        set(hl1,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % plot CW first
        [~, I] = sort(SampXAveAveAllAve(CondIComp(2,iCond),:));
        % use boundedline to plot which can also skip the nan point
        [hl2,hp] = boundedline(SampXAveAveAllAve(CondIComp(2,iCond),I),SampYAveAveAllAve(CondIComp(2,iCond),I),SampYAveAveAllSE(CondIComp(2,iCond),I));
        set(hl2,'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % iCondi = iCondi+1;
        % % add the significance
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, sigbarY(iCondi));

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

        legend([hl1,hl2],CondICompName,'FontSize',17,'Box','off')

        if iCond == 1
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Orginal Cur, deg')
        end
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 1. Targ location, Cur, Bootstrap, Zero mean, DeSta
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'Cur_Targ_2E_XY_DeSta_Cen_BootS_Shuff_SigBar';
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
            CurTargVelBootS = DataAll1(iSubj).sbd.CurTargVelBootS_DeSta_Cen;
            CurTargVelShuff = DataAll1(iSubj).sbd.CurTargVelShuff_DeSta_Cen;

            % load the bootstrap result
            SampXAveAve = CurTargVelBootS(iCond).SampXAveAve;
            SampYAveAve = CurTargVelBootS(iCond).SampYAveAve;
            % load the shuff result for the future comparision
            ShuffYAveAve = CurTargVelShuff(iCond).ShuffYAveAve;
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
        pVals = GroupStatR.pVals_Cur_AllCondi;
        % pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond});
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, pi/20);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-pi/18, pi/18])
        yticks([-pi/18, -pi/36, 0, pi/36, pi/18])
        yticklabels(rad2deg([-pi/18, -pi/36, 0, pi/36, pi/18]))

        if iCond == 2
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Cur, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    % GroupStatR.pVals_Cur_AllCondi = pVals;
    % saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 2. plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'Cur_Targ_2E_Polar_DeSta_BootS_Shuff_SigBar';

    RV = [0.12 0.13 0.14];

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

        rlim([-0.15, 0.15]);

        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',16)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 3. Cur, Targ, Combined, plot all the subjects data together with mean value across and sigbar, Combine CCW and CW 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'Cur_Targ_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    pVals = cell(1,4);
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];

        for iSubj = 1:SubjSize
            CurTargSpdBootS = DataAll1(iSubj).sbd.CurTargSpdBootS_DeSta_Comb_Cen;
            CurTargSpdShuff = DataAll1(iSubj).sbd.CurTargSpdShuff_DeSta_Comb_Cen;

            % load the bootstrap result
            SampXAveAve = CurTargSpdBootS(iCond).SampXAveAve;
            SampYAveAve = CurTargSpdBootS(iCond).SampYAveAve;
            % load the shuff result for the future comparision
            ShuffYAveAve = CurTargSpdShuff(iCond).ShuffYAveAve;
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
        %     SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        % pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        pVals = GroupStatR.pVals_Cur_CombCondi;
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond},'BHFDR', true);
        % pVals{iCond} = mafdr(pVals{iCond});
        % [~,~,~,pVals{iCond}] = fdr_bh(pVals{iCond},0.05);
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, pi/20);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-pi/18, pi/18])
        yticks([-pi/18, -pi/36, 0, pi/36, pi/18])
        yticklabels(rad2deg([-pi/18, -pi/36, 0, pi/36, pi/18]))

        if iCond == 2
            xlabel('Targ Direction at Sacc End, deg')
            ylabel('Cur, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    % GroupStatR.pVals_Cur_CombCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4. plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'Cur_Targ_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = [0.12 0.13 0.14];
    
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
    
    rlim([-0.15, 0.15]);

    title(CondICompName{iDir},'FontWeight','normal')
    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5.0 Process the bootstrap DeSta Cen Cur in Eye, Vel for each subject
% %% 9. Eye Location, Cur, DeSta, DeMean, bootstrap (I didnt process this one here)
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    winSize = pi/4;
    stepSize = pi/20;
    winRange = [0,2*pi];
    ReTime = 1000;
    ylimCurOri = [-1, 1]; ylimCurDeMean = [-1,1];

    clearvars YBootS YShuff pVals;

    for iSubj = 1:SubjSize
        iFigAcc = iFigAcc+1;
        figure(iFigAcc)
        set(gcf,'Position',[31,228,1486,712]);
        SaveName = [];
        SaveName = 'Cur_Eye_2E_XY_DeSta_0mean_BootS_Shuff'; % zero mean
        
        [userID, ~] = getInfo (PartInfo, iSubj);
        ResultDate = 'Mar10_26_AllPara_Targ_Eye_AllFig';
        ResultDir = [EachSubDir,'/',userID,'/ResultFig/',ResultDate,'/'];

        sbd = [];
        sbd = DataAll1(iSubj).sbd;

        for iCond = CondI
            nexttile;
            if iCond == 5
                set(gca, 'Visible', 'off'); % This hides the (2,1) tile
                nexttile; % This creates the (2,1) tile
            end

            datas1 = find(sbd.TarDir == iCond & (sbd.TrialStatus == 1 | sbd.TrialStatus == 5));
            XV = sbd.SacEnd2EAngWrap(datas1);
            YV = sbd.SacCurPara_PPD_AmpDirDeStaECen1(datas1);

            [YBootS(iCond), YShuff(iCond), pVals{iCond}] = ...
                F_CartPlot_Scat_BootS_Shuff_CartMean(XV,YV,iCond, ylimCurDeMean,0.8,ReTime,winSize,stepSize,winRange);

            if iCond == 1
                xlabel('Eye Direction at Sacc End')
                ylabel('Cur, Rmv Sta, Cen')
            end

            hold off

            set(gca,'FontSize',15)
            title(LegText{iCond},'FontWeight','normal')
        end

        saveas(gcf,[ResultDir,SaveName,'Subj_',userID,'.fig'])
        DataAll1(iSubj).sbd.CurEyeVelBootS_DeSta_Cen = YBootS;
        DataAll1(iSubj).sbd.CurEyeVelShuff_DeSta_Cen = YShuff;
        DataAll1(iSubj).sbd.StatR_pVals_Cur_Eye_DeSta_Cen = pVals;
    end
%     
% end
%% 5 Cur, Eye Loc, plot all the subjects data together with mean value across and sigbar, 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'Cur_Eye_2E_XY_DeSta_BootS_Shuff_SigBar';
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
            CurEyeVelBootS = DataAll1(iSubj).sbd.CurEyeVelBootS_DeSta_Cen;
            CurEyeVelShuff = DataAll1(iSubj).sbd.CurEyeVelShuff_DeSta_Cen;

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

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllStd(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % % plot the significance bar
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
        %     % SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % % do the FDR correction
        % % pVals{iCond} = mafdr(pVals{iCond});
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 60);

        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))

        p_values = GroupData.CurEyeVelBootSDeStaCen.pVals_2Shuff_Perm{iCond};
        clusters = GroupData.CurEyeVelBootSDeStaCen.pVals_2Shuff_Perm_Clust{iCond};
        % [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAll', ShuffYAveAveAll',...
        %     'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, 0.3);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-0.4,0.4])

        if iCond == 2
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('Cur, DeSta, Cen, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)

        % GroupData.CurEyeVelBootSDeStaCen.pVals_2Shuff_Perm{iCond} = p_values;
        % GroupData.CurEyeVelBootSDeStaCen.pVals_2Shuff_Perm_Clust{iCond} = clusters;
    end
    % % GroupStatR.pVals_Cur_AllCondi = pVals;
    % GroupData.CurEyeVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    % GroupData.CurEyeVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    % GroupData.CurEyeVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    % GroupData.CurEyeVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    % GroupData.CurEyeVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    % GroupData.CurEyeVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    % GroupData.CurEyeVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    % GroupData.CurEyeVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    % % GroupData.CurEyeVelBootSDeStaCen.ShuffYAveAveAllStd = ShuffYAveAveAllStd;
    % % GroupData.CurEyeVelBootSDeStaCen.ShuffYAveAveAllSE = ShuffYAveAveAllSE;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 6 plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'Cur_Eye_2E_Polar_DeSta_BootS_Shuff_SigBar';

    RV = [0.85 0.9 0.95];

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

        rlim([-1, 1]);

        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',16)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 7 Cur, Eye, Comb, plot all the subjects data together with mean value across and sigbar, Combine CCW and CW 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'Cur_Eye_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    pVals = cell(1,4);
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];

        for iSubj = 1:SubjSize
            CurEyeSpdBootS = DataAll1(iSubj).sbd.CurEyeSpdBootS_DeSta_Comb_Cen;
            CurEyeSpdShuff = DataAll1(iSubj).sbd.CurEyeSpdShuff_DeSta_Comb_Cen;

            % load the bootstrap result
            SampXAveAve = CurEyeSpdBootS(iCond).SampXAveAve;
            SampYAveAve = CurEyeSpdBootS(iCond).SampYAveAve;
            % load the shuff result for the future comparision
            ShuffYAveAve = CurEyeSpdShuff(iCond).ShuffYAveAve;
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
        %     SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond},'BHFDR', true);
        % pVals{iCond} = mafdr(pVals{iCond});
        % [~,~,~,pVals{iCond}] = fdr_bh(pVals{iCond},0.05);
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 60);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-1, 1])

        if iCond == 2
            xlabel('Saccade Direction at Sacc End, deg')
            ylabel('Cur, deg')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    GroupStatR.pVals_Cur_CombCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 8 plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'Cur_Eye_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = [0.85 0.9 0.95];
    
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
    
    rlim([-1, 1]);

    title(CondICompName{iDir},'FontWeight','normal')
    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 1. Target location, RT, Bootstrap, Zero mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'RT_Targ_2E_XY_DeSta_BootS_Shuff_SigBar';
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
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 60);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-80, 80])

        if iCond == 2
            xlabel('Target Direction at Sacc End, deg')
            ylabel('RT, ms')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    GroupStatR.pVals_RT_AllCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 2. plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'RT_Targ_2E_Polar_DeSta_BootS_Shuff_SigBar';

    RV = [25, 27, 29];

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

        rlim([-30, 30]);

        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',16)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 3. RT, targ, Combine, plot all the subjects data together with mean value across and sigbar, Combine CCW and CW 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'RT_Targ_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    pVals = cell(1,4);
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];

        for iSubj = 1:SubjSize
            RTTargSpdBootS = DataAll1(iSubj).sbd.RTTargVelBootS_DeSta_Cen_Comb;
            RTTargSpdShuff = DataAll1(iSubj).sbd.RTTargVelShuff_DeSta_Cen_Comb;

            % load the bootstrap result
            SampXAveAve = RTTargSpdBootS(iCond).SampXAveAve;
            SampYAveAve = RTTargSpdBootS(iCond).SampYAveAve;
            % load the shuff result for the future comparision
            ShuffYAveAve = RTTargSpdShuff(iCond).ShuffYAveAve;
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
        %     SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        pVals{iCond} = F_BootSStat_OneSamp_pV6_CartMean(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond},'BHFDR', true);
        % pVals{iCond} = mafdr(pVals{iCond});
        % [~,~,~,pVals{iCond}] = fdr_bh(pVals{iCond},0.05);
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 60);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-80, 80])

        if iCond == 2
            xlabel('Targ Direction at Sacc End, deg')
            ylabel('RT, ms')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    % GroupStatR.pVals_RT_CombCondi = pVals;
    GroupData.RTTargSpdBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    GroupData.RTTargSpdBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    GroupData.RTTargSpdBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    GroupData.RTTargSpdBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    GroupData.RTTargSpdBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    GroupData.RTTargSpdBootSDeStaCen.pVals_2Shuff = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4. plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'RT_Targ_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = [25, 27, 29];
    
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
    
    rlim([-30, 30]);

    title(CondICompName{iDir},'FontWeight','normal')
    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5 RT, Eye, plot all the subjects data together with mean value across and sigbar, 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'RT_Eye_2E_XY_DeSta_BootS_Shuff_SigBar';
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
            RTEyeVelBootS = DataAll1(iSubj).sbd.RTEyeVelBootS_DeSta_Cen;
            RTEyeVelShuff = DataAll1(iSubj).sbd.RTEyeVelShuff_DeSta_Cen;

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

        % use boundedline to plot which can also skip the nan point
        [hl,hp] = boundedline(SampXAveAveAllAve(iCond,:),SampYAveAveAllAve(iCond,:),SampYAveAveAllSE(iCond,:));
        set(hl,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.4,'EdgeColor','none')

        % % plot the significance bar
        % % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll, ...
        %     % SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % % do the FDR correction
        % % pVals{iCond} = mafdr(pVals{iCond});
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 60);

        p_values = GroupData.RTEyeVelBootSDeStaCen.pVals_2Shuff_Perm{iCond};
        clusters = GroupData.RTEyeVelBootSDeStaCen.pVals_2Shuff_Perm_Clust{iCond};
        % test the permutest stats zeros(size(SampYAveAveAllCondi{iCond}'))
        % [clusters, p_values, ~, ~ ] = permutest_omitNan(SampYAveAveAll', ShuffYAveAveAll',...
        %     'true', 0.05, 1000, 'true');
        F_CartPlotSigBar_Cluster(clusters, SampXAveAveAllAve(iCond,:), p_values, 0.05, 80);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-100, 100])

        if iCond == 2
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('RT deSta cen, ms')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
        % 
        % GroupData.RTEyeVelBootSDeStaCen.pVals_2Shuff_Perm{iCond} = p_values;
        % GroupData.RTEyeVelBootSDeStaCen.pVals_2Shuff_Perm_Clust{iCond} = clusters;
    end
    % GroupData.RTEyeVelBootSDeStaCen.SampXAveAveAllCondi = SampXAveAveAllCondi;
    % GroupData.RTEyeVelBootSDeStaCen.SampYAveAveAllCondi = SampYAveAveAllCondi;
    % GroupData.RTEyeVelBootSDeStaCen.ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
    % GroupData.RTEyeVelBootSDeStaCen.SampXAveAveAllAve = SampXAveAveAllAve;
    % GroupData.RTEyeVelBootSDeStaCen.SampYAveAveAllAve = SampYAveAveAllAve;
    % GroupData.RTEyeVelBootSDeStaCen.SampYAveAveAllStd = SampYAveAveAllStd;
    % GroupData.RTEyeVelBootSDeStaCen.SampYAveAveAllSE = SampYAveAveAllSE;
    % GroupData.RTEyeVelBootSDeStaCen.ShuffYAveAveAllAve = ShuffYAveAveAllAve;
    % GroupData.RTEyeVelBootSDeStaCen.ShuffYAveAveAllStd = ShuffYAveAveAllStd;
    % GroupData.RTEyeVelBootSDeStaCen.ShuffYAveAveAllSE = ShuffYAveAveAllSE;
    % GroupStatR.pVals_RT_AllCondi = pVals;
    % need to save data
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 6 plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'RT_Eye_2E_Polar_DeSta_BootS_Shuff_SigBar';

    RV = [33, 36, 39];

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

        rlim([-40, 40]);

        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',16)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 7 plot all the subjects data together with mean value across and sigbar, Combine CCW and CW 0mean
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'RT_Eye_2E_Comb_XY_DeSta_BootS_SignFlip_SigBar';
    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,4); 
    SampYAveAveAllCondi = cell(1,4);
    ShuffYAveAveAllCondi = cell(1,4);
    pVals = cell(1,4);
    ReTime = 1000;
    for iCond = CondIComp(1,2:end)
        nexttile;
        hold on
        SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];

        for iSubj = 1:SubjSize
            RTEyeSpdBootS = DataAll1(iSubj).sbd.RTEyeSpdBootS_DeSta_Comb_Cen;
            RTEyeSpdShuff = DataAll1(iSubj).sbd.RTEyeSpdShuff_DeSta_Comb_Cen;

            % load the bootstrap result
            SampXAveAve = RTEyeSpdBootS(iCond).SampXAveAve;
            SampYAveAve = RTEyeSpdBootS(iCond).SampYAveAve;
            % load the shuff result for the future comparision
            ShuffYAveAve = RTEyeSpdShuff(iCond).ShuffYAveAve;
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
        %     SampYAveAveAllAve(iCond,:), ShuffYAveAveAllAve(iCond,:), ReTime);
        % pVals{iCond} = F_BootSStat_GroupAve_pV5(SampYAveAveAll, ShuffYAveAveAll);
        pVals{iCond} = F_BootSStat_OneSamp_pV6(SampYAveAveAll, SampYAveAveAllAve(iCond,:), ReTime);
        % do the FDR correction
        % pVals{iCond} = mafdr(pVals{iCond},'BHFDR', true);
        % pVals{iCond} = mafdr(pVals{iCond});
        % [~,~,~,pVals{iCond}] = fdr_bh(pVals{iCond},0.05);
        F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, 60);

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim([-80, 80])

        if iCond == 2
            xlabel('Saccade Direction at Sacc End, deg')
            ylabel('RT, ms')
        end
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off
        title(LegText{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
    GroupStatR.pVals_RT_CombCondi = pVals;
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 8 plot the ave ending error in polar plot
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1,154,826,712]);
    SaveName = [];
    SaveName = 'RT_Eye_2E_Comb_Polar_DeSta_BootS_SignFlip_SigBar';
    
    RV = [33, 36, 39];
    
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
    
    rlim([-40, 40]);

    title(CondICompName{iDir},'FontWeight','normal')
    set(gca,'FontSize',16)
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end