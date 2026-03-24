clear;
close all;

% --- 設定 ---
% 前半（First）と後半（Second）のデータが格納されているディレクトリ
dirFirst = "./ProcessedData_First/";
dirSecond = "./ProcessedData_Second/";
conditions = {'対照', '近接', '前-遠方', '後-遠方'};

% --- データ読み込み ---
% ヘルパー関数を使用して、各ディレクトリ内の全被験者データを集計
allFirst = loadAllSessionData(dirFirst, 'All_First');
allSecond = loadAllSessionData(dirSecond, 'All_Second');

if isempty(allFirst) || isempty(allSecond)
    error('データが読み込めませんでした。ProcessedData_First/Second のパスと内容を確認してください。');
end

% --- 統計検定 (セッション間比較) ---
% RT.m に実装した compareWith メソッドを呼び出し、条件ごとの p値を取得
p_vals = allFirst.compareWith(allSecond);

% --- グラフ用データの作成 ---
% 中央値の取得
[cM1, nM1, ffM1, rfM1] = allFirst.getMedians();
[cM2, nM2, ffM2, rfM2] = allSecond.getMedians();
medians = [cM1, cM2; nM1, nM2; ffM1, ffM2; rfM1, rfM2];

% 四分位範囲の取得
[cQ1, nQ1, ffQ1, rfQ1] = allFirst.getQuantiles();
[cQ2, nQ2, ffQ2, rfQ2] = allSecond.getQuantiles();

% エラーバー（四分位範囲）の計算
errMin = medians - [cQ1(1), cQ2(1); nQ1(1), nQ2(1); ffQ1(1), ffQ2(1); rfQ1(1), rfQ2(1)];
errMax = [cQ1(2), cQ2(2); nQ1(2), nQ2(2); ffQ1(2), ffQ2(2); rfQ1(2), rfQ2(2)] - medians;

% --- グラフ描画 ---
figure('Units', 'Normalized', 'OuterPosition', [0, 0, 0.8, 0.8]);
b = bar(medians, 'grouped');
hold on;

% グループ化された棒グラフに対してエラーバーを正確な位置に配置
x_coords = zeros(4, 2);
for i = 1:2
    x_coords(:, i) = b(i).XEndPoints;
    errorbar(x_coords(:, i), medians(:, i), errMin(:, i), errMax(:, i), ...
        'k', 'linestyle', 'none', 'LineWidth', 1.5);
end

% --- 有意差表示のレイアウト調整 ---
current_max = max(max(medians + errMax));
y_step = current_max * 0.15;    % 有意差バー（線）を棒グラフから離すオフセット
ylim([0, current_max * 1.6]);   % テキストが収まるように y軸の上限を広げる

p_list = [p_vals.control, p_vals.near, p_vals.frontFar, p_vals.rearFar];

for k = 1:4
    if p_list(k) < 0.05
        % 有意差レベルに応じたアスタリスクの決定
        if p_list(k) < 0.01
            sig = '**';
        else
            sig = '*';
        end
        
        x1 = x_coords(k, 1);
        x2 = x_coords(k, 2);
        
        % 有意差バー（横線）の高さ（そのグループの最大値 + オフセット）
        local_max = max(medians(k,:) + errMax(k,:));
        y_line = local_max + y_step;
        
        % p値の表示形式を指数表記 (例: p = 6.09359e-04) に設定
        p_label = sprintf('p = %.5e', p_list(k));
        
        % セル配列を使用してアスタリスクとp値を改行して表示
        sig_label = {sig, p_label};
        
        % 有意差バー（横線）を描画
        line([x1, x2], [y_line, y_line], 'Color', 'k', 'LineWidth', 1.2);
        
        % テキストを描画（横線から少し浮かせることで圧迫感を解消）
        text_y = y_line + (y_step * 0.2);
        text((x1+x2)/2, text_y, sig_label, ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'bottom', ...
            'FontSize', 12, ...
            'FontWeight', 'bold');
    end
end

% グラフ装飾
title('セッション間比較（反応時間の中央値）');
ylabel('反応時間 [s]');
xticklabels(conditions);
legend('前半', '後半', 'Location', 'northeast');
grid on;
fontsize(gcf, 24, 'points');

% 保存
graphDir = './graphs';
if ~exist(graphDir, 'dir'); mkdir(graphDir); end
saveas(gcf, fullfile(graphDir, 'Comparison_First_vs_Second_RT.png'));

% --- ヘルパー関数: 指定セッションの全データを読み込み集計する ---
function allObj = loadAllSessionData(directory, sessionName)
    subdirs = dir(directory);
    subdirs = subdirs([subdirs.isdir]);
    subdirs = subdirs(~ismember({subdirs.name}, {'.', '..'}));
    
    allObj = [];
    for i = 1:length(subdirs)
        subdir = subdirs(i).name;
        try
            % 各条件のCSVファイルを読み込む
            c = readtable(fullfile(directory, subdir, "controlRT.csv"));
            n = readtable(fullfile(directory, subdir, "nearRT.csv"));
            ff = readtable(fullfile(directory, subdir, "frontFarRT.csv"));
            rf = readtable(fullfile(directory, subdir, "rearFarRT.csv"));
            
            % RTクラスのインスタンス作成、またはデータの追加
            if isempty(allObj)
                allObj = RT(sessionName, c, n, ff, rf);
            else
                allObj = allObj.addData(c, n, ff, rf);
            end
        catch
            % ファイルが欠けている被験者などはスキップ
            continue;
        end
    end
end