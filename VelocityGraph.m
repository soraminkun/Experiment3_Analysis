% -----------------------------------------------------------------
% メインスクリプト: VelocityGraph
% -----------------------------------------------------------------
clear;
close all; 
directory = "./processedData/"; 

subdirs = dir(directory);
subdirs = subdirs([subdirs.isdir]);
subdirs = subdirs(~ismember({subdirs.name}, {'.', '..'}));

subjects = Velocity.empty(0, 0);
all_subject = Velocity.empty(1, 0);

% --- データ読み込み ---
for i = 1:length(subdirs)
    subdirName = subdirs(i).name;
    if exist(fullfile(directory, subdirName, "controlVelocity.csv"), 'file') ~= 2
        continue;
    end
    try
        control = readtable(fullfile(directory, subdirName, "controlVelocity.csv"));
        near = readtable(fullfile(directory, subdirName, "nearVelocity.csv"));
        frontFar = readtable(fullfile(directory, subdirName, "frontFarVelocity.csv"));
        rearFar = readtable(fullfile(directory, subdirName, "rearFarVelocity.csv"));
        
        metaFilePath = fullfile(directory, subdirName, "meta.json");
        meta = jsondecode(fileread(metaFilePath));
        
        subject = Velocity(subdirName, control, near, frontFar, rearFar);
        subjects = [subjects, subject];
        if isempty(all_subject)
            all_subject = Velocity('All', control, near, frontFar, rearFar);
        else
            all_subject = all_subject.addData(control, near, frontFar, rearFar);
        end
    catch ME
        warning(['Error: ', subdirName, ' - ', ME.message]);
    end
end

if ~isempty(subjects)
    [~, idx] = sort(arrayfun(@(x) x.name, subjects, 'UniformOutput', false));
    subjects = subjects(idx);
end
subjects_all = [subjects, all_subject];

graphDir = './graphs';
if ~exist(graphDir, 'dir'), mkdir(graphDir); end

% -----------------------------------------------------------------
% グラフ描画実行
% -----------------------------------------------------------------

% 1. Kruskal-Wallis (中央値の比較 - 棒グラフ)
%disp('=====================================================');
%disp('--- Graph 1: Kruskal-Wallis (Everyone: Median Bar) ---');
%drawGraphKruskal(subjects_all, fullfile(graphDir, 'Graph_Median_KW_Everyone.png'), false);

disp('=====================================================');
disp('--- Graph 3: Kruskal-Wallis (All: Median Bar) ---');
drawGraphKruskal(all_subject, fullfile(graphDir, 'Graph_Median_KW_All.png'), true);


% 2. Levene (ばらつきの比較)
%disp('=====================================================');
%disp('--- Graph 2: Levene (Everyone: IQR Bar) ---');
%drawGraphLevene(subjects_all, fullfile(graphDir, 'Graph_Dispersion_Levene_Everyone.png'), false);

disp('=====================================================');
disp('--- Graph 4: Levene (All: Boxplot) ---');
drawBoxPlot(all_subject, fullfile(graphDir, 'Graph_Dispersion_Levene_All_Boxplot.png'), true);

disp("全ての処理が完了しました。");


% =================================================================
%   ローカル関数定義
% =================================================================

%% 関数1: 中央値のグラフ (棒グラフ) - Kruskal-Wallis用
function drawGraphKruskal(subjectList, fileName, verbose)
    if isempty(subjectList), return; end
    
    nSub = length(subjectList);
    Median = zeros(nSub, 4);
    ErrMin = zeros(nSub, 4);
    ErrMax = zeros(nSub, 4);
    
    for i=1:nSub
        s = subjectList(i);
        [cM, nM, ffM, rfM] = s.getMedians();
        Median(i,:) = [cM, nM, ffM, rfM];
        [cQ, nQ, ffQ, rfQ] = s.getQuantiles();
        ErrMin(i,:) = [cM-cQ(1), nM-nQ(1), ffM-ffQ(1), rfM-rfQ(1)];
        ErrMax(i,:) = [cQ(2)-cM, nQ(2)-nM, ffQ(2)-ffM, rfQ(2)-rfM];
    end
    
    YData = Median * 3.6; % km/h
    EMin = ErrMin * 3.6;
    EMax = ErrMax * 3.6;
    
    setupBarGraph(nSub, YData, EMin, EMax, '速度の中央値 (Kruskal-Wallis検定)', '速度 [km/h]');
    runStatsAndDrawLines(subjectList, 'kruskal', verbose, nSub, YData, EMax, false);
    decorateAxes(subjectList);
    saveas(gcf, fileName);
end

%% 関数2: ばらつき(IQR)のグラフ (棒グラフ) - Levene(全員)用
function drawGraphLevene(subjectList, fileName, verbose)
    if isempty(subjectList), return; end
    
    nSub = length(subjectList);
    IQRData = zeros(nSub, 4);
    
    for i=1:nSub
        s = subjectList(i);
        [cIQR, nIQR, ffIQR, rfIQR] = s.getIQRs();
        IQRData(i,:) = [cIQR, nIQR, ffIQR, rfIQR];
    end
    
    YData = IQRData * 3.6; % km/h
    Zeros = zeros(size(YData));
    
    setupBarGraph(nSub, YData, Zeros, Zeros, '速度のばらつき(IQR) (Levene検定)', 'IQR [km/h]');
    runStatsAndDrawLines(subjectList, 'levene', verbose, nSub, YData, Zeros, false);
    decorateAxes(subjectList);
    saveas(gcf, fileName);
end

%% 関数3: 箱ひげ図 (Boxplot) - Levene(All)用
function drawBoxPlot(subject, fileName, verbose)
    if isempty(subject), return; end
    
    % データを結合して行列化 (パディング付き)
    dataList = {subject.control, subject.near, subject.frontFar, subject.rearFar};
    maxLen = max(cellfun(@length, dataList));
    plotData = nan(maxLen, 4);
    for k=1:4
        plotData(1:length(dataList{k}), k) = dataList{k} * 3.6; % km/hに変換
    end
    
    figure('Units', 'Normalized', 'OuterPosition', [0, 0, 0.8, 0.8]);
    h = boxplot(plotData, 'Labels', {'対照', '近接', '前-遠方', '後-遠方'}, ...
            'Widths', 0.6);
    set(h, 'LineWidth', 2.0); % ここで線の太さを 2.0 に設定 (標準は0.5)
    hold on;
    
    title('運転速度の分散');
    ylabel('速度 [km/h]');
    fontsize(gcf, 24, 'points');
    
    % Y軸調整
    ymax = max(plotData(:));
    if ~isnan(ymax)
        ylim([30, 90]);
    end
    
    % 統計検定ラインの描画 (Boxplot上の最大値をベースに描画)
    YMaxFake = max(plotData, [], 1, 'omitnan'); 
    
    % nSub=1, isBoxplot=true として呼び出し
    runStatsAndDrawLines(subject, 'levene', verbose, 1, YMaxFake, zeros(size(YMaxFake)), true);
    
    saveas(gcf, fileName);
end


%% 共通: 棒グラフセットアップ
function setupBarGraph(nSub, YData, EMin, EMax, gTitle, yLabel)
    if nSub == 1
        figure('Units', 'Normalized', 'OuterPosition', [0, 0, 0.5, 0.8]);
        cats = categorical({'対照', '近接', '前-遠方', '後-遠方'});
        cats = reordercats(cats, {'対照', '近接', '前-遠方', '後-遠方'});
        b = bar(cats, YData);
    else
        figure('Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
        b = bar(YData);
    end
    
    hold on;
    if nSub == 1
        x = 1:4;
        errorbar(x, YData, EMin, EMax, 'k', 'linestyle', 'none', 'LineWidth', 1.5);
    else
        [~, nbars] = size(YData);
        x = nan(nbars, nSub);
        for k=1:nbars, x(k,:) = b(k).XEndPoints; end
        errorbar(x.', YData, EMin, EMax, 'k', 'linestyle', 'none');
    end
    
    title(gTitle);
    ylabel(yLabel);
    fontsize(gcf, 24, 'points');
    
    ymax = max(YData(:) + EMax(:));
    if ymax > 0, ylim([0, ymax * 1.3]); else, ylim([0, 100]); end
end

%% 共通: 検定実行とライン描画ループ
function runStatsAndDrawLines(subjectList, testType, verbose, nSub, YData, EMax, isBoxplot)
    if nargin < 7, isBoxplot = false; end
    pairs = {
        'Control_vs_Near',     1, 2, 1;
        'FrontFar_vs_RearFar', 3, 4, 1;
        'Near_vs_FrontFar',    2, 3, 2;
        'Control_vs_FrontFar', 1, 3, 3;
        'Near_vs_RearFar',     2, 4, 4;
        'Control_vs_RearFar',  1, 4, 5;
    };
    
    baseYStep = max(YData(:)) * 0.1;
    
    if isBoxplot || nSub == 1
        xCoords = [1, 2, 3, 4];
    else
        hBar = findobj(gca, 'Type', 'bar');
        xCoordsMat = zeros(4, nSub); 
        for k=1:4
            seriesIdx = 5-k; 
            if seriesIdx <= length(hBar)
                xCoordsMat(k,:) = hBar(seriesIdx).XEndPoints;
            end
        end
    end

    for i = 1:nSub
        subj = subjectList(i);
        
        % ★★★ ここで正規性の検定 (Shapiro-Wilk) を実行 ★★★
        if verbose
            subj.swtest(verbose);
        end

        if strcmp(testType, 'kruskal')
            p = subj.kruskalwallis(verbose);
            if p < 0.05
                p_vals = subj.ranksum(verbose);
            else
                if verbose, fprintf('  >> %s: NS (p=%.3e)\n', subj.name, p); end
                p_vals = struct();
            end
        else % levene
            p = subj.levenetest(verbose);
            if p < 0.05
                p_vals = subj.pairwise_levene(verbose);
            else
                if verbose, fprintf('  >> %s: NS (p=%.3e)\n', subj.name, p); end
                p_vals = struct();
            end
        end
        
        if ~isempty(fieldnames(p_vals))
            if isBoxplot
                 thisYMax = max(YData); 
                 x_pos = xCoords;
            elseif nSub == 1
                 thisYMax = max(YData + EMax);
                 x_pos = xCoords;
            else
                 thisYMax = max(YData(i,:) + EMax(i,:));
                 x_pos = xCoordsMat(:, i)';
            end
            
            for k=1:size(pairs,1)
                pName = pairs{k,1};
                if isfield(p_vals, pName)
                    pval = p_vals.(pName);
                    if pval < 0.05
                        idx1 = pairs{k,2}; idx2 = pairs{k,3}; lvl = pairs{k,4};
                        drawSigLine(x_pos(idx1), x_pos(idx2), thisYMax, baseYStep, baseYStep*0.6, lvl, pval);
                    end
                end
            end
        end
    end
end

%% 共通: 軸装飾
function decorateAxes(subjectList)
    if length(subjectList) > 1
        legend("対照", "近接", "前遠方", "後方遠方", 'Location', 'northwest');
        names = arrayfun(@(x) x.name, subjectList, 'UniformOutput', false);
        xticklabels(names);
    end
end

%% 共通: ライン描画
function drawSigLine(x1, x2, baseY, step, inc, level, pval)
    if pval < 0.01, sigStr = "**"; else, sigStr = "*"; end
    if pval < 0.001, pLabel = "p<0.001"; else, pLabel = sprintf("p=%.3f", pval); end
    
    txt = sigStr + " " + pLabel;
    yPos = baseY + step + (level * inc);
    
    line([x1, x2], [yPos, yPos], 'Color', 'k', 'LineWidth', 1.0);
    text((x1 + x2)/2, yPos, txt, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 9);
end