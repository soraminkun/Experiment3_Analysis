clear;
close all;

% --- 解析対象のルートディレクトリをリスト化 ---
root_dirs = {"./ProcessedData_First/", "./ProcessedData_Second/"};

for dIdx = 1:length(root_dirs)
    directory = root_dirs{dIdx};
    
    % ディレクトリが存在するか確認
    if ~exist(directory, 'dir')
        fprintf('スキップ: ディレクトリが見つかりません (%s)\n', directory);
        continue;
    end
    
    fprintf('\n========== 処理開始: %s ==========\n', directory);
    
    % セッション名を取得（ファイル名識別の用）
    if contains(directory, "First")
        prefix = "First_";
    elseif contains(directory, "Second")
        prefix = "Second_";
    else
        prefix = "Other_";
    end

    % --- データの初期化 ---
    subjects = RT.empty(0, 0);
    all = RT.empty(1, 0);
    age = [];

    % ディレクトリ内のすべてのサブディレクトリを取得
    subdirs = dir(directory);
    subdirs = subdirs([subdirs.isdir]);  % ディレクトリのみを取得
    subdirs = subdirs(~ismember({subdirs.name}, {'.', '..'}));  % '.'と'..'を除外

    % 各サブディレクトリに対してRTクラスのインスタンスを作成
    for i = 1:length(subdirs)
        subdirName = subdirs(i).name;
        if exist(fullfile(directory, subdirName, "controlRT.csv"), 'file') ~= 2
            fprintf('Skipping %s: "controlRT.csv" not found.\n', subdirName);
            continue;
        end
        disp(subdirName);

        try
            control = readtable(fullfile(directory, subdirName, "controlRT.csv"));
            near = readtable(fullfile(directory, subdirName, "nearRT.csv"));
            frontFar = readtable(fullfile(directory, subdirName, "frontFarRT.csv"));
            rearFar = readtable(fullfile(directory, subdirName, "rearFarRT.csv"));
        catch ME
            warning('Could not read CSV files for %s. Skipping this subject.', subdirName);
            disp(ME.message);
            continue;
        end

        metaFilePath = fullfile(directory, subdirName, "meta.json");
        metaContent = fileread(metaFilePath);
        meta = jsondecode(metaContent);
        age = [age, str2double(meta.age)];
        
        subject = RT(meta.view, control, near, frontFar, rearFar);
        subjects = [subjects, subject];

        if isempty(all)
            all = RT('All', control, near, frontFar, rearFar);
        else
            all = all.addData(control, near, frontFar, rearFar);
        end
    end

    % データがない場合は次へ
    if isempty(subjects)
        fprintf('データが見つかりませんでした。次へ進みます。\n');
        continue;
    end

    % ソート
    subjects = sortData(subjects);

    % 年齢の表示
    if ~isempty(age)
        fprintf("\n年齢\n平均: %.2f\n標準偏差: %.2f\n", mean(age), std(age));
    end

    % --- 統計検定とグラフ描画 ---
    fprintf('\n--- 正規性検定 (シャピロ・ウィルク) ---\n');
    if ~isempty(all)
        try
            [cP, nP, ffP, rfP] = all.swtest();
            fprintf('対照: %f, 近接: %f, 前-遠方: %f, 後-遠方: %f\n', cP, nP, ffP, rfP);
        catch ME
            warning('エラーが発生しました。');
        end
        
        % 全被験者集計データ (ファイル名に prefix を追加)
        showOneData(all, char(prefix + "PDT_RT_All_Graph_4cond.png"));
    end

    % 個別被験者データ
    %showData(subjects, char(prefix + "PDT_RT_Subjects_Graph_4cond.png"));

    % 見逃し率
    showMissRateGraph(subjects, char(prefix + "PDT_MissRate_Graph.png"));
    %showSubjectMissRateGraph(subjects, char(prefix + "PDT_Subject_MissRate_Graph.png"));

    fprintf('\n========== 処理終了: %s ==========\n', directory);
end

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
    [cM, nM, ffM, rfM] = subject.getMedians();
    Median = [cM; nM; ffM; rfM];
    
    % --- ★追加: 最大値と最小値の差を計算して表示 ---
    maxMedian = max(Median);
    minMedian = min(Median);
    diffMedian = maxMedian - minMedian;
    
    % 最大・最小だった条件を特定（参考用）
    condNames = {'Control', 'Near', 'FrontFar', 'RearFar'};
    [~, maxIdx] = max(Median);
    [~, minIdx] = min(Median);
    
    fprintf('\n--- 中央値の範囲 (Range) ---\n');
    fprintf('  最大値: %.4f (%s)\n', maxMedian, condNames{maxIdx});
    fprintf('  最小値: %.4f (%s)\n', minMedian, condNames{minIdx});
    fprintf('  差 (Max - Min): %.4f\n', diffMedian);
    fprintf('--------------------------\n');
    % ------------------------------------------------

    [cQ, nQ, ffQ, rfQ] = subject.getQuantiles();
    errorMin = [cM-cQ(1); nM-nQ(1); ffM-ffQ(1); rfM-rfQ(1)];
    errorMax = [cQ(2)-cM; nQ(2)-nM; ffQ(2)-ffM; rfQ(2)-rfM];
        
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
            'Near_vs_FrontFar',     2,    3,    2; % Level 2
            'Control_vs_FrontFar',  1,    3,    3; % Level 3
            'Control_vs_RearFar',   1,    4,    4; % Level 4
            'FrontFar_vs_RearFar',  3,    4,    5; % Level 5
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
    title("実験２ 前半","FontSize",36);
    ylabel("反応時間[s]");
    ylim_current = ylim;
    ylim([0, 0.9]);
    legend("反応時間の中央値", "四分位範囲", 'Location', 'northwest'); 
    xticklabels(["対照", "近接", "前-遠方", "後-遠方"]);
    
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
        [cM, nM, ffM, rfM] = subject.getMedians();
        Median(i, :) = [cM, nM, ffM, rfM];
        [cQ, nQ, ffQ, rfQ] = subject.getQuantiles();
        errorMin(i, :) = Median(i, :) - [cQ(1), nQ(1), ffQ(1), rfQ(1)];
        errorMax(i, :) = [cQ(2), nQ(2), ffQ(2), rfQ(2)] - Median(i, :);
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
    legend("対照", "近接", "前-遠方", "後-遠方", 'Location', 'northeastoutside');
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
        [cRate, nRate, ffRate, rfRate] = subject.getMissingRate();
        MissingRates(i, :) = [cRate, nRate, ffRate, rfRate];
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
    legend("対照", "近接", "前-遠方", "後-遠方", 'Location', 'northeastoutside');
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
        [cRate, nRate, ffRate, rfRate] = subjects(i).getMissingRate();
        MissingRate(i, :) = [cRate, nRate, ffRate, rfRate];
    end

    % --- 統計検定 ---
    fprintf('--- 統計検定の結果 ---\n');
    
    % 1. 正規性の検定 (シャピロ・ウィルク検定)
    conditionLabels = ["対照", "近接", "前-遠方", "後-遠方"];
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
    title('実験２ 前半','FontSize',50);
    ylabel('見逃し率 [%]');
    ylim([0, max(max(ylim), 15)]);
    xticklabels(["対照", "近接", "前-遠方", "後-遠方"]);
    %xtickangle(45);
    legend('平均見逃し率', '標準誤差', 'Location', 'northeast');

    graphDir = './graphs';
    if ~exist(graphDir, 'dir'), mkdir(graphDir); end
    saveas(gcf, fullfile(graphDir, fileName));
end

