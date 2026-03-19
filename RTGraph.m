clear;
directory = "./processedData/"; %processedData , ExperiencedData, noExperienceData 
% ディレクトリ内のすべてのサブディレクトリを取得
subdirs = dir(directory);
subdirs = subdirs([subdirs.isdir]);  % ディレクトリのみを取得
subdirs = subdirs(~ismember({subdirs.name}, {'.', '..'}));  % '.'と'..'を除外

% RTクラスの配列を宣言
subjects = RT.empty(0, 0);
all = RT.empty(1, 0);

% 年齢
age = [];


% 各サブディレクトリに対してRTクラスのインスタンスを作成
for i = 1:length(subdirs)
    subdirName = subdirs(i).name;
    % ファイルの存在をチェック (代表としてleftControlRT.csv)
    if exist(fullfile(directory, subdirName, "controlRT.csv"), 'file') ~= 2
        fprintf('Skipping %s: "controlRT.csv" not found.\n', subdirName);
        continue;
    end
    disp(subdirName);

    % 各CSVファイルを読み込む
    try
        control = readtable(fullfile(directory, subdirName, "controlRT.csv"));
        near = readtable(fullfile(directory, subdirName, "nearRT.csv"));
        leftFar = readtable(fullfile(directory, subdirName, "leftFarRT.csv"));
        rearFar = readtable(fullfile(directory, subdirName, "rearFarRT.csv"));
    catch ME
        warning('Could not read all 6 CSV files for %s. Skipping this subject.', subdirName);
        disp(ME.message);
        continue;
    end

    % meta.jsonファイルを読み込む
    metaFilePath = fullfile(directory, subdirName, "meta.json");
    metaContent = fileread(metaFilePath);
    meta = jsondecode(metaContent);
    disp(meta.name);
    age = [age, str2double(meta.age)];
    
    % RTクラスのインスタンスを作成
    subject = RT(meta.view, control, near, leftFar, rearFar);
    subjects = [subjects, subject];

    if isempty(all)
        all = RT('All', control, near, leftFar, rearFar);
    else
        all = all.addData(control, near, leftFar, rearFar);
    end

end

% ソートしてallを結合
subjects = sortData(subjects);

%subjects = [subjects, all];

% subjects


% 年齢の平均と標準偏差を表示
if ~isempty(age)
    fprintf("\n年齢\n平均: %.2f\n標準偏差: %.2f\n", mean(age), std(age));
end


% (RTGraph.mのメインスクリプトの最後の方、グラフ描画関数の呼び出し前に追加)

%% --- 正規性の検定 (シャピロ・ウィルク検定) ---
fprintf('\n--- 全データセットの正規性検定 (シャピロ・ウィルク検定) ---\n');
if ~isempty(all)
    try
        [cP, nP, lfP, rfP] = all.swtest();
        fprintf('対照条件 p値: %f\n', cP);
        fprintf('近接条件 p値: %f\n', nP);
        fprintf('左-遠方条件 p値: %f\n', lfP);
        fprintf('後-遠方条件 p値: %f\n', rfP);
    catch ME
        warning('シャピロ・ウィルク検定の実行中にエラーが発生しました。');
        disp(ME.message);
    end
else
    disp('データがありません。正規性検定をスキップしました。');
end
fprintf('-----------------------------------------------------\n\n');

% 全被験者集計データを検定結果付きで表示
if ~isempty(all)
    showOneData(all, 'PDT_RT_All_Graph_4cond.png');
end

%個別被験者データを表示
if ~isempty(subjects)
    showData(subjects, 'PDT_RT_Subjects_Graph_4cond.png');
end
% 
% 見逃し率のグラフを表示・保存
if ~isempty(subjects)
    showMissRateGraph(subjects, 'PDT_MissRate_Graph.png');
end

if ~isempty(subjects)
    showSubjectMissRateGraph(subjects, 'PDT_Subject_MissRate_Graph.png');
end

%見逃し率の度数以上でフィルタリングしたグラフを表示・保存
%outputFileName = 'PDT_MissRate_Filtered39.7_Graph.png';
%showFilteredMissRateGraphByAngle(directory, subdirs, 39.7, outputFileName);

% 特定の水平角度でフィルタリングした見逃し率のグラフを表示・保存
%outputFileName = 'PDT_MissRate_SpecificAngle39.7_2Graph.png';
%showMissRateGraphForSpecificAngle(directory, subdirs, 39.7, outputFileName);


% 
% Left/Rearを統合した3条件の反応時間グラフを表示・保存
% if ~isempty(all)
%     showCombinedRTGraph(all, 'PDT_RT_Combined_Graph.png');
% end


function sortedData = sortData(data)
    if isempty(data)
        sortedData = data;
        return;
    end
    names = arrayfun(@(x) x.name, data, 'UniformOutput', false);
    [~, sortedIndices] = sort(names);
    sortedData = data(sortedIndices);
end


% 一つの結果を検定結果付きで表示する関数

function showOneData(subject, fileName)
    % 1. 中央値の取得
    [cM, nM, lfM, rfM] = subject.getMedians();
    Median = [cM; nM; lfM; rfM];
    
    % --- ★追加: 最大値と最小値の差を計算して表示 ---
    maxMedian = max(Median);
    minMedian = min(Median);
    diffMedian = maxMedian - minMedian;
    
    % 最大・最小だった条件を特定（参考用）
    condNames = {'Control', 'Near', 'LeftFar', 'RearFar'};
    [~, maxIdx] = max(Median);
    [~, minIdx] = min(Median);
    
    fprintf('\n--- 中央値の範囲 (Range) ---\n');
    fprintf('  最大値: %.4f (%s)\n', maxMedian, condNames{maxIdx});
    fprintf('  最小値: %.4f (%s)\n', minMedian, condNames{minIdx});
    fprintf('  差 (Max - Min): %.4f\n', diffMedian);
    fprintf('--------------------------\n');
    % ------------------------------------------------

    [cQ, nQ, lfQ, rfQ] = subject.getQuantiles();
    errorMin = [cM-cQ(1); nM-nQ(1); lfM-lfQ(1); rfM-rfQ(1)];
    errorMax = [cQ(2)-cM; nQ(2)-nM; lfQ(2)-lfM; rfQ(2)-rfM];
        
    figure;
    b = bar(Median);
    hold on;
    errorbar(b.XEndPoints, Median, errorMin, errorMax, 'k', 'linestyle', 'none', 'LineWidth', 2.0);
    
    % クラスカル・ウォリス検定
    p_kruskal = subject.kruskalwallis();
    % (※ここでRT.m側で自動的に統計量Chi-sqなどが表示されます)
    
    if p_kruskal < 0.05
        p_values_struct = subject.ranksum();

        % --- ▼ 有意差バーの表示レベルを調整 ▼ ---
        pairs_to_show = {
            % Pair Name,            Idx1, Idx2, Level
            'Control_vs_Near',      1,    2,    1; % Level 1
            'Near_vs_LeftFar',      2,    3,    2; % Level 2
            'Control_vs_LeftFar',   1,    3,    3; % Level 3
            'Control_vs_RearFar',   1,    4,    4; % Level 4
            'LeftFar_vs_RearFar',   3,    4,    5; % Level 5
            'Near_vs_RearFar',      2,    4,    6; % Level 6
        };
        % --- ▲ 有意差バーの表示レベルを調整 ▲ ---

        y_max = max(b.YData' + errorMax);
        y_step = (max(ylim) - min(ylim)) * 0.08;

        for k = 1:size(pairs_to_show, 1)
            pair_name = pairs_to_show{k, 1};
            if ~isfield(p_values_struct, pair_name), continue; end

            p_val = p_values_struct.(pair_name);

            if p_val < 0.05
                % p値に応じたアスタリスクを設定
                if p_val < 0.01
                    sig_star = '**';
                else
                    sig_star = '*';
                end
                
                % --- ▼ p値の表示桁数を6桁に固定 ▼ ---
                p_label = sprintf('p = %.5e', p_val);
                sig_label = sprintf('%s %s', sig_star, p_label);
                % --- ▲ p値の表示桁数を6桁に固定 ▲ ---

                idx1 = pairs_to_show{k, 2};
                idx2 = pairs_to_show{k, 3};
                y_level = y_max + pairs_to_show{k, 4} * y_step;
                line([b.XEndPoints(idx1), b.XEndPoints(idx2)], [y_level, y_level], 'Color', 'k');
                text((b.XEndPoints(idx1) + b.XEndPoints(idx2))/2, y_level, sig_label, ...
                    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 10);
            end
        end
    end
    hold off;

    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 0.8, 0.8]);
    fontsize(gcf, 24, 'points');
    title("PDTへの反応時間（中央値）");
    ylabel("反応時間[s]");
    ylim_current = ylim;
    ylim([0, 0.9]);
    legend("反応時間の中央値", "四分位範囲", 'Location', 'northwest'); 
    xticklabels(["対照", "近接", "左-遠方", "後-遠方"]);
    
    graphDir = './graphs';
    if ~exist(graphDir, 'dir'), mkdir(graphDir); end
    saveas(gcf, fullfile(graphDir, fileName));
end

% 各被験者データを表示する関数 (6条件版)
% --- 変更: 4条件の被験者別データ表示関数 ---
function showData(subjects, fileName)
    num_subjects = length(subjects);
    if num_subjects == 0; return; end

    Median = zeros(num_subjects, 4);
    errorMin = zeros(num_subjects, 4);
    errorMax = zeros(num_subjects, 4);
    subjectNames = cell(num_subjects, 1);

    for i = 1:num_subjects
        subject = subjects(i);
        subjectNames{i} = subject.name;
        [cM, nM, lfM, rfM] = subject.getMedians();
        Median(i, :) = [cM, nM, lfM, rfM];
        [cQ, nQ, lfQ, rfQ] = subject.getQuantiles();
        errorMin(i, :) = Median(i, :) - [cQ(1), nQ(1), lfQ(1), rfQ(1)];
        errorMax(i, :) = [cQ(2), nQ(2), lfQ(2), rfQ(2)] - Median(i, :);
    end

    % 棒グラフの描画
    figure;
    b = bar(Median, 'grouped');
    hold on;
    
    % ▼▼▼ エラー修正箇所 ▼▼▼
    [ngroups, nbars] = size(Median);
    
    % 被験者数に応じてエラーバーの座標計算を分岐
    if ngroups > 1
        % 複数の被験者（グループ）がいる場合のロジック
        x_coords = nan(nbars, ngroups);
        for i = 1:nbars
            x_coords(i,:) = b(i).XEndPoints;
        end
        errorbar(x_coords', Median, errorMin, errorMax, 'k', 'linestyle', 'none', 'LineWidth', 1.5);
    else
        % 被験者が一人の場合のロジック (bは単一のBarオブジェクト)
        x_coords = b.XEndPoints; % b.XEndPointsは1x4の行ベクトル
        errorbar(x_coords, Median, errorMin, errorMax, 'k', 'linestyle', 'none', 'LineWidth', 1.5);
    end
    % ▲▲▲ エラー修正箇所 ▲▲▲

    hold off;

    % グラフの装飾
    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
    fontsize(gcf, 28, 'points')
    title("PDTへの反応時間（中央値）- 被験者別");
    ylabel("反応時間[s]");
    ylim_current = ylim;
    ylim([0, ylim_current(2) * 1.1]);
    legend("対照", "近接", "左-遠方", "後-遠方", 'Location', 'northeastoutside');
    xticklabels(subjectNames);
    %xtickangle(45);

    % グラフを保存
    graphDir = './graphs';
    if ~exist(graphDir, 'dir'), mkdir(graphDir); end
    saveas(gcf, fullfile(graphDir, fileName));
end

% 各被験者の見逃し率をグラフ描画・保存する関数
function showSubjectMissRateGraph(subjects, fileName)
    num_subjects = length(subjects);
    if num_subjects == 0; return; end

    % 各被験者の見逃し率と名前を格納する変数を初期化
    MissingRates = zeros(num_subjects, 4);
    subjectNames = cell(num_subjects, 1);

    % 各被験者のデータをループで取得
    for i = 1:num_subjects
        subject = subjects(i);
        subjectNames{i} = subject.name;
        
        % RTクラスから見逃し率を取得
        [cRate, nRate, lfRate, rfRate] = subject.getMissingRate();
        MissingRates(i, :) = [cRate, nRate, lfRate, rfRate];
    end

    % 棒グラフの描画
    figure;
    % 見逃し率をパーセント表示にするため100を掛ける
    bar(MissingRates * 100, 'grouped');
    
    % グラフの装飾
    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
    fontsize(gcf, 28, 'points');
    title("PDTの見逃し率 - 被験者別");
    ylabel("見逃し率 [%]");
    ylim_current = ylim;
    ylim([0, max(ylim_current(2), 20)]); % Y軸の上限を調整
    legend("対照", "近接", "左-遠方", "後-遠方", 'Location', 'northeastoutside');
    xticklabels(subjectNames);
    
    % グラフを保存
    graphDir = './graphs';
    if ~exist(graphDir, 'dir'), mkdir(graphDir); end
    saveas(gcf, fullfile(graphDir, fileName));
    fprintf('%s として、被験者別の見逃し率グラフを保存しました。\n', fileName);
end

% 見逃し率のグラフを描画・保存する関数
function showMissRateGraph(subjects, fileName)
    num_subjects = length(subjects);
    if num_subjects < 2, disp('見逃し率グラフをスキップ: 被験者数が足りません。'); return; end

    MissingRate = zeros(num_subjects, 4);
    for i = 1:num_subjects
        [cRate, nRate, lfRate, rfRate] = subjects(i).getMissingRate();
        MissingRate(i, :) = [cRate, nRate, lfRate, rfRate];
    end

    % --- 統計検定 ---
    fprintf('--- 統計検定の結果 ---\n');
    
    % 1. 正規性の検定 (シャピロ・ウィルク検定)
    conditionLabels = ["対照", "近接", "左-遠方", "後-遠方"];
    fprintf('正規性の検定 (シャピロ・ウィルク検定):\n');
    for i = 1:width(MissingRate)
        % データが2つ以下だと検定できないためスキップ
        if sum(~isnan(MissingRate(:, i))) > 2
            [~, pValue] = swtest(MissingRate(:, i));
            fprintf('  %s条件 p値: %f\n', conditionLabels(i), pValue);
        else
            fprintf('  %s条件: データ数が不足しているため検定をスキップしました。\n', conditionLabels(i));
        end
    end

% 2. クラスカル・ウォリス検定を実行
    [p_kruskal, tbl, ~] = kruskalwallis(MissingRate, [], 'off');
    
    % 統計量(Chi-sq)と自由度を取得
    chi_sq = tbl{2, 5};
    df = tbl{2, 3};
    
    fprintf('見逃し率のクラスカル・ウォリス検定:\n');
    fprintf('  Chi-sq = %.4f, df = %d, p = %.5e\n', chi_sq, df, p_kruskal);
    
    % 3. クラスカル・ウォリス検定で有意差がなかった場合、ANOVAを実行
    alpha = 0.05; % 有意水準
    if p_kruskal >= alpha
        fprintf('クラスカル・ウォリス検定で有意差が見られなかったため、追加でANOVAを実行します。\n');
        [p_anova, tbl_anova, ~] = anova1(MissingRate, [], 'off');
        f_stat = tbl_anova{2, 5}; % F値
        df_anova = tbl_anova{2, 3};
        fprintf('見逃し率の一元配置分散分析(ANOVA) F(%.0f, %.0f) = %.4f, p = %.5e\n', ...
                 df_anova, tbl_anova{3,3}, f_stat, p_anova);
    end
    fprintf('---------------------\n');

    % --- グラフ描画 ---
    meanMissRate = mean(MissingRate, 1);
    % 標準誤差を計算
    semMissRate = std(MissingRate, 0, 1) ./ sqrt(num_subjects);

    figure;
    b = bar(meanMissRate * 100);
    hold on;
    % errorbarに標準誤差を渡す
    errorbar(b.XEndPoints, meanMissRate * 100, semMissRate * 100, 'k', 'linestyle', 'none', 'LineWidth', 2.0);
    hold off;

    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
    fontsize(gcf, 28, 'points');
    title('PDTの見逃し率（平均）');
    ylabel('見逃し率 [%]');
    ylim([0, max(max(ylim), 15)]);
    xticklabels(["対照", "近接", "左-遠方", "後-遠方"]);
    %xtickangle(45);
    legend('平均見逃し率', '標準誤差', 'Location', 'northeast');

    graphDir = './graphs';
    if ~exist(graphDir, 'dir'), mkdir(graphDir); end
    saveas(gcf, fullfile(graphDir, fileName));
end

% 水平角度でフィルタリングした見逃し率のグラフ描画と検定を行う関数
function showFilteredMissRateGraphByAngle(directory, subdirs, minAngle, fileName)
    fprintf('\n--- 水平角度%g度以上に限定した見逃し率の検定とグラフ描画 ---\n', minAngle);
    
    num_subjects = length(subdirs);
    if num_subjects < 2
        disp('処理をスキップ: 被験者数が足りません。');
        return;
    end

    % 各被験者・各条件のフィルタリング後見逃し率を格納する行列
    FilteredMissingRate = zeros(num_subjects, 4);
    
    % 各被験者ディレクトリをループ
    for i = 1:num_subjects
        subdirName = subdirs(i).name;
        
        % CSVファイルへのパスを定義
        controlPath = fullfile(directory, subdirName, "controlRT.csv");
        nearPath = fullfile(directory, subdirName, "nearRT.csv");
        leftFarPath = fullfile(directory, subdirName, "leftFarRT.csv");
        rearFarPath = fullfile(directory, subdirName, "rearFarRT.csv");

        if ~exist(controlPath, 'file') || ~exist(nearPath, 'file') || ~exist(leftFarPath, 'file') || ~exist(rearFarPath, 'file')
            fprintf('Skipping %s: 必要なCSVファイルが見つかりません。\n', subdirName);
            FilteredMissingRate(i, :) = NaN;
            continue;
        end
        
        try
            controlData = readtable(controlPath);
            nearData = readtable(nearPath);
            leftFarData = readtable(leftFarPath);
            rearFarData = readtable(rearFarPath);
        catch ME
            warning('CSVファイルの読み込み中にエラーが発生しました (%s)。スキップします。', subdirName);
            disp(ME.message);
            FilteredMissingRate(i, :) = NaN;
            continue;
        end
        
        conditions = {controlData, nearData, leftFarData, rearFarData};
        rates = zeros(1, 4);
        for j = 1:length(conditions)
            data = conditions{j};
            filteredData = data(data.HDegree >= minAngle, :);
            totalTrials = height(filteredData);
            if totalTrials == 0
                rates(j) = NaN;
            else
                missedTrials = sum(ismissing(filteredData.RT));
                rates(j) = missedTrials / totalTrials;
            end
        end
        FilteredMissingRate(i, :) = rates;
    end

    % --- 統計検定 ---
    fprintf('検定結果:\n');
    conditionLabels = ["対照", "近接", "左-遠方", "後-遠方"];
    fprintf('正規性の検定 (シャピロ・ウィルク検定):\n');
    for i = 1:width(FilteredMissingRate)
        validData = FilteredMissingRate(~isnan(FilteredMissingRate(:, i)), i);
        if length(validData) > 2
            [~, pValue] = swtest(validData);
            fprintf('  %s条件 p値: %f\n', conditionLabels(i), pValue);
        else
            fprintf('  %s条件: データ数が不足しているため検定をスキップしました。\n', conditionLabels(i));
        end
    end

    validRows = all(~isnan(FilteredMissingRate), 2);
    if sum(validRows) > 1
        % クラスカル・ウォリス検定 (ノンパラメトリック)
        [p_kruskal, ~, ~] = kruskalwallis(FilteredMissingRate(validRows, :), [], 'off');
        fprintf('クラスカル・ウォリス検定 p値: %e\n', p_kruskal);
        
        % ★★★★★★★★★★★★★★★★★★★★★★★★
        % ここに追加：一元配置分散分析 (パラメトリック)
        [p_anova, ~, ~] = anova1(FilteredMissingRate(validRows, :), [], 'off');
        fprintf('一元配置分散分析(ANOVA) p値: %e\n', p_anova);
        % ★★★★★★★★★★★★★★★★★★★★★★★★

    else
        fprintf('統計検定: 有効なデータが不足しているためスキップしました。\n');
    end
    fprintf('-----------------------------------------------------\n\n');



    % --- グラフ描画 ---
    % NaNを無視して平均と標準誤差を計算
    meanRate = mean(FilteredMissingRate, 1, 'omitnan');
    % 各条件で有効な（NaNでない）被験者数をカウント
    validSubjectCounts = sum(~isnan(FilteredMissingRate), 1);
    semRate = std(FilteredMissingRate, 0, 1, 'omitnan') ./ sqrt(validSubjectCounts);

    figure;
    b = bar(meanRate * 100); % パーセント表示
    hold on;
    errorbar(b.XEndPoints, meanRate * 100, semRate * 100, 'k', 'linestyle', 'none', 'LineWidth', 2.0);
    hold off;

    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
    fontsize(gcf, 28, 'points');
    title(sprintf('PDTの見逃し率（平均）- 水平角度%g°以上に限定', minAngle));
    ylabel('見逃し率 [%]');
    ylim([0, max(max(ylim), 50)]); % Y軸の上限を調整
    xticklabels(conditionLabels);
    legend('平均見逃し率', '標準誤差', 'Location', 'northeast');

    graphDir = './graphs';
    if ~exist(graphDir, 'dir'), mkdir(graphDir); end
    saveas(gcf, fullfile(graphDir, fileName));
    fprintf('%s として、フィルタリング後の見逃し率グラフを保存しました。\n', fileName);
end

% 指定した特定の角度の見逃し率を解析・描画する関数
function showMissRateGraphForSpecificAngle(directory, subdirs, specificAngle, fileName)
    fprintf('\n--- 水平角度が%g度に完全一致する試行の見逃し率解析 ---\n', specificAngle);
    
    num_subjects = length(subdirs);
    if num_subjects < 2
        disp('処理をスキップ: 被験者数が足りません。');
        return;
    end

    % 各被験者・各条件のフィルタリング後見逃し率を格納する行列
    SpecificAngleMissingRate = zeros(num_subjects, 4);
    
    % 各被験者ディレクトリをループ
    for i = 1:num_subjects
        subdirName = subdirs(i).name;
        
        controlPath = fullfile(directory, subdirName, "controlRT.csv");
        nearPath = fullfile(directory, subdirName, "nearRT.csv");
        leftFarPath = fullfile(directory, subdirName, "leftFarRT.csv");
        rearFarPath = fullfile(directory, subdirName, "rearFarRT.csv");

        if ~exist(controlPath, 'file') || ~exist(nearPath, 'file') || ~exist(leftFarPath, 'file') || ~exist(rearFarPath, 'file')
            fprintf('Skipping %s: 必要なCSVファイルが見つかりません。\n', subdirName);
            SpecificAngleMissingRate(i, :) = NaN;
            continue;
        end
        
        try
            controlData = readtable(controlPath);
            nearData = readtable(nearPath);
            leftFarData = readtable(leftFarPath);
            rearFarData = readtable(rearFarPath);
        catch ME
            warning('CSVファイルの読み込み中にエラーが発生しました (%s)。スキップします。', subdirName);
            disp(ME.message);
            SpecificAngleMissingRate(i, :) = NaN;
            continue;
        end
        
        conditions = {controlData, nearData, leftFarData, rearFarData};
        rates = zeros(1, 4);
        for j = 1:length(conditions)
            data = conditions{j};
            
            % ★★★ 変更点 ★★★
            % フィルタリング条件を「以上 (>=)」から「完全一致 (==)」に変更
            filteredData = data(data.HDegree == specificAngle, :);
            % ★★★★★★★★★★★★★
            
            totalTrials = height(filteredData);
            if totalTrials == 0
                rates(j) = NaN; % 該当データがない場合はNaN
            else
                missedTrials = sum(ismissing(filteredData.RT));
                rates(j) = missedTrials / totalTrials;
            end
        end
        SpecificAngleMissingRate(i, :) = rates;
    end

    % --- 統計検定 ---
    fprintf('検定結果:\n');
    conditionLabels = ["対照", "近接", "左-遠方", "後-遠方"];
    fprintf('正規性の検定 (シャピロ・ウィルク検定):\n');
    for i = 1:width(SpecificAngleMissingRate)
        validData = SpecificAngleMissingRate(~isnan(SpecificAngleMissingRate(:, i)), i);
        if length(validData) > 2
            [~, pValue] = swtest(validData);
            fprintf('  %s条件 p値: %f\n', conditionLabels(i), pValue);
        else
            fprintf('  %s条件: データ数が不足しているため検定をスキップしました。\n', conditionLabels(i));
        end
    end

    validRows = all(~isnan(SpecificAngleMissingRate), 2);
    if sum(validRows) > 1
        [p_kruskal, ~, ~] = kruskalwallis(SpecificAngleMissingRate(validRows, :), [], 'off');
        fprintf('クラスカル・ウォリス検定 p値: %e\n', p_kruskal);
        
        [p_anova, ~, ~] = anova1(SpecificAngleMissingRate(validRows, :), [], 'off');
        fprintf('一元配置分散分析(ANOVA) p値: %e\n', p_anova);
    else
        fprintf('統計検定: 有効なデータが不足しているためスキップしました。\n');
    end
    fprintf('-----------------------------------------------------\n\n');

    % --- グラフ描画 ---
    meanRate = mean(SpecificAngleMissingRate, 1, 'omitnan');
    validSubjectCounts = sum(~isnan(SpecificAngleMissingRate), 1);
    semRate = std(SpecificAngleMissingRate, 0, 1, 'omitnan') ./ sqrt(validSubjectCounts);

    figure;
    b = bar(meanRate * 100);
    hold on;
    errorbar(b.XEndPoints, meanRate * 100, semRate * 100, 'k', 'linestyle', 'none', 'LineWidth', 2.0);
    hold off;

    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
    fontsize(gcf, 28, 'points');
    title(sprintf('PDTの見逃し率（平均）- 水平角度%g°に限定', specificAngle));
    ylabel('見逃し率 [%]');
    ylim([0, max(max(ylim), 50)]);
    xticklabels(conditionLabels);
    legend('平均見逃し率', '標準誤差', 'Location', 'northeast');

    graphDir = './graphs';
    if ~exist(graphDir, 'dir'), mkdir(graphDir); end
    saveas(gcf, fullfile(graphDir, fileName));
    fprintf('%s として、特定角度の見逃し率グラフを保存しました。\n', fileName);
end



% Left/Rearを統合した3条件の反応時間グラフを描画する関数
function showCombinedRTGraph(all_subjects, fileName)
    % 1. LeftとRearのデータを結合して3条件のデータを作成
    combined_control = [all_subjects.leftControl; all_subjects.rearControl];
    combined_near = [all_subjects.leftNear; all_subjects.rearNear];
    combined_far = [all_subjects.leftFar; all_subjects.rearFar];

    % 2. 統計検定
    % クラスカル・ウォリス検定で3群間に差があるか検定
    data_for_test = {combined_control, combined_near, combined_far};
    % 各ベクトルの長さを揃えるためにNaNでパディング
    max_len = max(cellfun(@length, data_for_test));
    padded_array = nan(max_len, 3);
    for i = 1:3
        data = data_for_test{i};
        padded_array(1:length(data), i) = data;
    end
    [p_kruskal, ~, ~] = kruskalwallis(padded_array, [], 'off');
    fprintf('統合データ（3条件）のクラスカル・ウォリス検定 p値: %e\n', p_kruskal);

    % 多重比較 (ウィルコクソンの順位和検定)
    p_values = struct();
    if p_kruskal < 0.05
        [p, ~, ~] = ranksum(combined_control, combined_near);
        p_values.control_vs_near = p;
        [p, ~, ~] = ranksum(combined_control, combined_far);
        p_values.control_vs_far = p;
        [p, ~, ~] = ranksum(combined_near, combined_far);
        p_values.near_vs_far = p;
        disp('統合データ（3条件）の多重比較結果:');
        disp(p_values);
    end

    % 3. 描画用データを計算（中央値と四分位範囲）
    Medians = [median(combined_control); median(combined_near); median(combined_far)];
    
    q_control = quantile(combined_control, [0.25 0.75]);
    q_near = quantile(combined_near, [0.25 0.75]);
    q_far = quantile(combined_far, [0.25 0.75]);

    errorMin = Medians - [q_control(1); q_near(1); q_far(1)];
    errorMax = [q_control(2); q_near(2); q_far(2)] - Medians;

    % 4. グラフ描画
    figure; % 新しいウィンドウで描画
    b = bar(Medians);
    hold on;
    
    % エラーバー (四分位範囲)
    x_coords = b.XEndPoints;
    errorbar(x_coords, Medians, errorMin, errorMax, 'k', 'linestyle', 'none', 'LineWidth', 2.0);

    % 多重比較の結果（有意差スター）を描画
    if p_kruskal < 0.05
        y_max = max(b.YEndPoints + errorMax');
        y_step = max(ylim) * 0.05; % Y軸の5%をステップサイズとする

        pairs_to_show = {'control_vs_near', 1, 2, y_max + 1 * y_step; ...
                         'control_vs_far',  1, 3, y_max + 2 * y_step; ...
                         'near_vs_far',     2, 3, y_max + 1 * y_step};

        for i = 1:size(pairs_to_show, 1)
            pair_name = pairs_to_show{i,1};
            if ~isfield(p_values, pair_name), continue; end
            p_val = p_values.(pair_name);

            if p_val < 0.05
                if p_val < 0.01; sig_label = '**'; else; sig_label = '*'; end
                
                x1 = b.XEndPoints(pairs_to_show{i,2});
                x2 = b.XEndPoints(pairs_to_show{i,3});
                y_level = pairs_to_show{i,4};

                line([x1, x2], [y_level, y_level], 'Color', 'k', 'LineWidth', 1.5);
                text((x1 + x2)/2, y_level, sig_label, ...
                     'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 14);
            end
        end
    end
    
    hold off;

    % 5. グラフの装飾
    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
    fontsize(gcf, 24, 'points');
    title('PDT 反応時間 (左右・前後統合)');
    ylabel('反応時間[s]');
    ylim_current = ylim;
    ylim([0, ylim_current(2) * 1.1]); % 上に余白を確保
    xticklabels(["対照条件", "近接条件", "遠方条件"]);
    legend("反応時間の中央値", "四分位範囲", 'Location', 'northeast');
    
    % 6. グラフを保存
    graphDir = './graphs';
    if ~exist(graphDir, 'dir'), mkdir(graphDir); end
    saveas(gcf, fullfile(graphDir, fileName));
    fprintf('%s として統合反応時間グラフを保存しました。\n', fileName);
end
