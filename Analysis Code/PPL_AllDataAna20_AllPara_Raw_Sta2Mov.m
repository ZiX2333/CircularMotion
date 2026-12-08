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

%% 1. Curvature， Compare moving conditons to stationary
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'Cur_Eye_2E_XY_Mov2Sta';
    sigbarY = [0.13+0.01, 0.13+0.02, 0.13+0.03];

    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,8); 
    SampYAveAveAllCondi = cell(1,8);
    ShuffYAveAveAllCondi = cell(1,8);
    pVals = cell(1,8); 
    ReTime = 1000;
    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = 0;
        hl = [];
        hold on
        for iCond = CondIComp(iDir,1:end)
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
                [SampXAveAve, I] = sort(SampXAveAve);
                SampYAveAve = SampYAveAve(I);
                ShuffYAveAve = ShuffYAveAve(I);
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

            [~, I] = sort(SampXAveAveAllAve(iCond,:));
            % use boundedline to plot which can also skip the nan point
            [hl{iCond},hp] = boundedline(SampXAveAveAllAve(iCond,I),SampYAveAveAllAve(iCond,I),SampYAveAveAllSE(iCond,I));
            set(hl{iCond},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
            set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')
            
            % change the statistic calculation into compare to stationary condition
            if iCond ~= 1
                pVals{iCond} = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}, SampYAveAveAllCondi{1},...
                    SampYAveAveAllAve(iCond,:), SampYAveAveAllAve(1,:), ReTime);
                iCondi = iCondi+1;
                F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, sigbarY(iCondi));
            end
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
        yline(sigbarY,'LineWidth',1,'LineStyle',':');
        hold off

        if iDir == 1
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('Orginal Cur, deg')
            legend([hl{1},hl{2},hl{3},hl{4}],SpdName,'FontSize',17,'Box','off','Location','southeast')
        end
        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',17)

        GroupData.CurEyeVelDir(iDir).SampXAveAveAllCondi = SampXAveAveAllCondi;
        GroupData.CurEyeVelDir(iDir).SampYAveAveAllCondi = SampYAveAveAllCondi;
        GroupData.CurEyeVelDir(iDir).ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
        GroupData.CurEyeVelDir(iDir).SampXAveAveAllAve = SampXAveAveAllAve;
        GroupData.CurEyeVelDir(iDir).SampYAveAveAllAve = SampYAveAveAllAve;
        GroupData.CurEyeVelDir(iDir).SampYAveAveAllStd = SampYAveAveAllStd;
        GroupData.CurEyeVelDir(iDir).ShuffYAveAveAllAve = ShuffYAveAveAllAve;
        GroupData.CurEyeVelDir(iDir).SampYAveAveAllSE = SampYAveAveAllSE;
        GroupData.CurEyeVelDir(iDir).pVals = pVals;

    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 2. Compare CCW to CW， curvature
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'Cur_Eye_2E_XY_CCW2CW';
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
            xlabel('Eye Direction at Sacc End, deg')
            ylabel('Orginal Cur, deg')
        end
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 3. Ang Err, Compare moving conditons to stationary
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'AngErr_Targ_2E_XY_Mov2Sta';
    sigbarY = deg2rad([24,26,28]);

    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,8); 
    SampYAveAveAllCondi = cell(1,8);
    ShuffYAveAveAllCondi = cell(1,8);
    pVals = cell(1,8); 
    ReTime = 1000;
    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = 0;
        hl = [];
        hold on
        for iCond = CondIComp(iDir,1:end)
            SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
            for iSubj = 1:SubjSize
                AngErrTargVelBootS = DataAll1(iSubj).sbd.AngErrTargVelBootS;
                AngErrTargVelShuff = DataAll1(iSubj).sbd.AngErrTargVelShuff;

                % load the bootstrap result
                SampXAveAve = AngErrTargVelBootS(iCond).SampXAveAve;
                SampYAveAve = AngErrTargVelBootS(iCond).SampYAveAve;
                % load the shuff result for the future comparision
                ShuffYAveAve = AngErrTargVelShuff(iCond).ShuffYAveAve;
                if iDir == 2 && iCond == 1
                    SampYAveAve = -SampYAveAve;
                end
                
                % combine the result
                SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
                SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
                ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

                % sort the result
                [SampXAveAve, I] = sort(SampXAveAve);
                SampYAveAve = SampYAveAve(I);
                ShuffYAveAve = ShuffYAveAve(I);
            end

            SampXAveAveAllCondi{iCond} = SampXAveAveAll;
            SampYAveAveAllCondi{iCond} = SampYAveAveAll;
            ShuffYAveAveAllCondi{iCond} = ShuffYAveAveAll;
            % plot all subject's data
            SampXAveAveAllAve(iCond,:) = wrapTo2Pi(circ_mean_nan(SampXAveAveAll));
            SampYAveAveAllAve(iCond,:) = circ_mean_nan(SampYAveAveAll);
            SampYAveAveAllStd(iCond,:) = circ_std_nan(SampYAveAveAll);
            ShuffYAveAveAllAve(iCond,:) = circ_mean_nan(ShuffYAveAveAll);
            SampYAveAveAllSE(iCond,:) = SampYAveAveAllStd(iCond,:)/sqrt(SubjSize);

            [~, I] = sort(SampXAveAveAllAve(iCond,:));
            % use boundedline to plot which can also skip the nan point
            [hl{iCond},hp] = boundedline(SampXAveAveAllAve(iCond,I),SampYAveAveAllAve(iCond,I),SampYAveAveAllSE(iCond,I));
            set(hl{iCond},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
            set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

            % change the statistic calculation into compare to stationary condition
            if iCond ~= 1
                pVals{iCond} = F_BootSStat_TwoSamp_pV5(SampYAveAveAllCondi{iCond}, SampYAveAveAllCondi{1},...
                    SampYAveAveAllAve(iCond,:), SampYAveAveAllAve(1,:), ReTime);
                iCondi = iCondi+1;
                F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, sigbarY(iCondi));
            end
        end

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        ylim(deg2rad([-30,30]))
        yticks(deg2rad(-30:15:30))
        yticklabels(-30:15:30)
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        yline(sigbarY,'LineWidth',1,'LineStyle',':');
        hold off

        if iDir == 1
            xlabel('Targ Direction at Sacc End, deg')
            ylabel('Ang Err, deg')
            legend([hl{1},hl{2},hl{3},hl{4}],SpdName,'FontSize',17,'Box','off','Location','southeast')
        end
        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',17)

        GroupData.AngErrTargVelDir(iDir).SampXAveAveAllCondi = SampXAveAveAllCondi;
        GroupData.AngErrTargVelDir(iDir).SampYAveAveAllCondi = SampYAveAveAllCondi;
        GroupData.AngErrTargVelDir(iDir).ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
        GroupData.AngErrTargVelDir(iDir).SampXAveAveAllAve = SampXAveAveAllAve;
        GroupData.AngErrTargVelDir(iDir).SampYAveAveAllAve = SampYAveAveAllAve;
        GroupData.AngErrTargVelDir(iDir).SampYAveAveAllStd = SampYAveAveAllStd;
        GroupData.AngErrTargVelDir(iDir).ShuffYAveAveAllAve = ShuffYAveAveAllAve;
        GroupData.AngErrTargVelDir(iDir).SampYAveAveAllSE = SampYAveAveAllSE;
        GroupData.AngErrTargVelDir(iDir).pVals = pVals;
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 4. Compare CCW to CW, Ang err
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'AngErr_Targ_2E_XY_CCW2CW';
    iCondi = 0;
    

    for iCond = CondIComp(1,2:end)
        iCondi = iCondi+1;
        subplot(1,3,iCondi)
        hold on
        % plot CCW first
        [~, I] = sort(SampXAveAveAllAve(CondIComp(1,iCond),:));
        % use boundedline to plot which can also skip the nan point
        [hl1,hp] = boundedline(SampXAveAveAllAve(CondIComp(1,iCond),I),SampYAveAveAllAve(CondIComp(1,iCond),I),SampYAveAveAllStd(CondIComp(1,iCond),I));
        set(hl1,'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % plot CW first
        [~, I] = sort(SampXAveAveAllAve(CondIComp(2,iCond),:));
        % use boundedline to plot which can also skip the nan point
        [hl2,hp] = boundedline(SampXAveAveAllAve(CondIComp(2,iCond),I),SampYAveAveAllAve(CondIComp(2,iCond),I),SampYAveAveAllStd(CondIComp(2,iCond),I));
        set(hl2,'color',colorRGB2(iCond,:),'LineStyle','--','LineWidth',3);
        set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

        % iCondi = iCondi+1;
        % % add the significance
        % F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, sigbarY(iCondi));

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

        legend([hl1,hl2],CondICompName,'FontSize',17,'Box','off')

        if iCond == 1
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Ang Err, deg')
        end
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 5. Amp Err, Compare moving conditons to stationary
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'AmpErr_Targ_2E_XY_Mov2Sta';
    sigbarY = [1.2, 1.5, 1.8];

    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,8); 
    SampYAveAveAllCondi = cell(1,8);
    ShuffYAveAveAllCondi = cell(1,8);
    pVals = cell(1,8); 
    ReTime = 1000;
    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = 0;
        hl = [];
        hold on
        for iCond = CondIComp(iDir,1:end)
            SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
            for iSubj = 1:SubjSize
                AmpErrTargVelBootS = DataAll1(iSubj).sbd.AmpErrTargVelBootS;
                AmpErrTargVelShuff = DataAll1(iSubj).sbd.AmpErrTargVelShuff;

                % load the bootstrap result
                SampXAveAve = AmpErrTargVelBootS(iCond).SampXAveAve;
                SampYAveAve = AmpErrTargVelBootS(iCond).SampYAveAve;
                % load the shuff result for the future comparision
                ShuffYAveAve = AmpErrTargVelShuff(iCond).ShuffYAveAve;
                
                % combine the result
                SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
                SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
                ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

                % sort the result
                [SampXAveAve, I] = sort(SampXAveAve);
                SampYAveAve = SampYAveAve(I);
                ShuffYAveAve = ShuffYAveAve(I);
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

            [~, I] = sort(SampXAveAveAllAve(iCond,:));
            % use boundedline to plot which can also skip the nan point
            [hl{iCond},hp] = boundedline(SampXAveAveAllAve(iCond,I),SampYAveAveAllAve(iCond,I),SampYAveAveAllSE(iCond,I));
            set(hl{iCond},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
            set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

            % change the statistic calculation into compare to stationary condition
            if iCond ~= 1
                pVals{iCond} = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}, SampYAveAveAllCondi{1},...
                    SampYAveAveAllAve(iCond,:), SampYAveAveAllAve(1,:), ReTime);
                iCondi = iCondi+1;
                F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, sigbarY(iCondi));
            end
        end

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        xlim(deg2rad([-5,365]))
        ylim([-4, 2])
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        yline(sigbarY,'LineWidth',1,'LineStyle',':');
        hold off

        if iDir == 1
            xlabel('Targ Direction at Sacc End, deg')
            ylabel('Amp Err, deg')
            legend([hl{1},hl{2},hl{3},hl{4}],SpdName,'FontSize',17,'Box','off','Location','southeast')
        end
        title(CondICompName{iDir},'FontWeight','normal')
        set(gca,'FontSize',17)
        GroupData.RTTargVelDir(iDir).SampXAveAveAllCondi = SampXAveAveAllCondi;
        GroupData.RTTargVelDir(iDir).SampYAveAveAllCondi = SampYAveAveAllCondi;
        GroupData.RTTargVelDir(iDir).ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
        GroupData.RTTargVelDir(iDir).SampXAveAveAllAve = SampXAveAveAllAve;
        GroupData.RTTargVelDir(iDir).SampYAveAveAllAve = SampYAveAveAllAve;
        GroupData.RTTargVelDir(iDir).SampYAveAveAllStd = SampYAveAveAllStd;
        GroupData.RTTargVelDir(iDir).ShuffYAveAveAllAve = ShuffYAveAveAllAve;
        GroupData.RTTargVelDir(iDir).SampYAveAveAllSE = SampYAveAveAllSE;
        GroupData.RTTargVelDir(iDir).pVals = pVals;
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 6. Compare CCW to CW， Amp Err
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'AmpErr_Targ_2E_XY_CCW2CW';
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
        ylim([-4, 2])
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        legend([hl1,hl2],CondICompName,'FontSize',17,'Box','off')

        if iCond == 1
            xlabel('Target Direction at Sacc End, deg')
            ylabel('Amp Err, deg')
        end
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 7. RT, Compare moving conditons to stationary
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[31,228,1486,712]);
    SaveName = [];
    SaveName = 'RT_Targ_2E_XY_Mov2Sta';
    sigbarY = [285, 290, 295];

    SampXAveAveAllAve = []; SampYAveAveAllAve = []; SampYAveAveAllStd = []; SampYAveAveAllSE = [];
    SampXAveAveAllCondi = cell(1,8); 
    SampYAveAveAllCondi = cell(1,8);
    ShuffYAveAveAllCondi = cell(1,8);
    pVals = cell(1,8); 
    ReTime = 1000;
    for iDir = 1:2
        subplot(1,2,iDir)
        iCondi = 0;
        hl = [];
        hold on
        for iCond = CondIComp(iDir,1:end)
            SampYAveAveAll = []; SampXAveAveAll = []; ShuffYAveAveAll = [];
            for iSubj = 1:SubjSize
                RTEyeVelBootS = DataAll1(iSubj).sbd.RTEyeVelBootS;
                RTEyeVelShuff = DataAll1(iSubj).sbd.RTEyeVelShuff;

                % load the bootstrap result
                SampXAveAve = RTEyeVelBootS(iCond).SampXAveAve;
                SampYAveAve = RTEyeVelBootS(iCond).SampYAveAve;
                % load the shuff result for the future comparision
                ShuffYAveAve = RTEyeVelShuff(iCond).ShuffYAveAve;
                
                % combine the result
                SampYAveAveAll = [SampYAveAveAll;SampYAveAve];
                SampXAveAveAll = [SampXAveAveAll;SampXAveAve];
                ShuffYAveAveAll = [ShuffYAveAveAll; ShuffYAveAve];

                % sort the result
                [SampXAveAve, I] = sort(SampXAveAve);
                SampYAveAve = SampYAveAve(I);
                ShuffYAveAve = ShuffYAveAve(I);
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

            [~, I] = sort(SampXAveAveAllAve(iCond,:));
            % use boundedline to plot which can also skip the nan point
            [hl{iCond},hp] = boundedline(SampXAveAveAllAve(iCond,I),SampYAveAveAllAve(iCond,I),SampYAveAveAllSE(iCond,I));
            set(hl{iCond},'color',colorRGB2(iCond,:),'LineStyle','-','LineWidth',3);
            set(hp,'FaceColor',colorRGB2(iCond,:),'FaceAlpha',0.2,'EdgeColor','none')

            % change the statistic calculation into compare to stationary condition
            if iCond ~= 1
                pVals{iCond} = F_BootSStat_TwoSamp_pV7(SampYAveAveAllCondi{iCond}, SampYAveAveAllCondi{1},...
                    SampYAveAveAllAve(iCond,:), SampYAveAveAllAve(1,:), ReTime);
                iCondi = iCondi+1;
                F_CartPlotSigBar(SampXAveAveAllAve(iCond,I), pVals{iCond}(I), 0.05, sigbarY(iCondi));
            end
        end

        xticks(deg2rad([0,90,180,270,360]))
        xticklabels([90,180,270,0,90])
        xlim(deg2rad([-5,365]))
        xlim(deg2rad([-5,365]))
        ylim([180, 300])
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

        % GroupData.RTTargVelDir(iDir).SampXAveAveAllCondi = SampXAveAveAllCondi;
        % GroupData.RTTargVelDir(iDir).SampYAveAveAllCondi = SampYAveAveAllCondi;
        % GroupData.RTTargVelDir(iDir).ShuffYAveAveAllCondi = ShuffYAveAveAllCondi;
        % GroupData.RTTargVelDir(iDir).SampXAveAveAllAve = SampXAveAveAllAve;
        % GroupData.RTTargVelDir(iDir).SampYAveAveAllAve = SampYAveAveAllAve;
        % GroupData.RTTargVelDir(iDir).SampYAveAveAllStd = SampYAveAveAllStd;
        % GroupData.RTTargVelDir(iDir).ShuffYAveAveAllAve = ShuffYAveAveAllAve;
        % GroupData.RTTargVelDir(iDir).SampYAveAveAllSE = SampYAveAveAllSE;
        % GroupData.RTTargVelDir(iDir).pVals = pVals;
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end

%% 8. Compare CCW to CW， RT
% SecNum = SecNum+1;
% if ismember(SecNum,SecPlots)
    iFigAcc = iFigAcc+1;
    figure(iFigAcc)
    set(gcf,'Position',[1513,547,1384,388]);
    SaveName = [];
    SaveName = 'RT_Targ_2E_XY_CCW2CW';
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
        ylim([180, 300])
        xline(pi/2,'LineWidth',1.5,'LineStyle',':');
        xline(pi,'LineWidth',1.5,'LineStyle',':');
        xline(3*pi/2,'LineWidth',1.5,'LineStyle',':');
        hold off

        legend([hl1,hl2],CondICompName,'FontSize',17,'Box','off')

        if iCond == 1
            xlabel('Target Direction at Sacc End, deg')
            ylabel('RT, ms')
        end
        title(SpdName{iCond},'FontWeight','normal')
        set(gca,'FontSize',17)
    end
%     saveas(gcf,[ResultDir,SaveName,CondName,'Subj_',userID,'.fig'])
% end
