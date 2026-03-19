clear;
close all;

% --- データ読み込み ---
directory = "./processedData/";

% ディレクトリ内のすべてのサブディレクトリを取得
subdirs = dir(directory);
subdirs = subdirs([subdirs.isdir]);  % ディレクトリのみを取得
subdirs = subdirs(~ismember({subdirs.name}, {'.', '..'}));  % '.'と'..'を除外

% 4条件のテーブルを初期化
controlTable = table();
nearTable = table();
leftFarTable = table(); % leftFar条件用のテーブル
rearFarTable = table(); % rearFar条件用のテーブル

for i = 1:length(subdirs)
    subdirName = subdirs(i).name;
    disp(subdirName);

    % 各CSVファイルのパスを作成
    controlPath = fullfile(directory, subdirName, "controlRT.csv");
    nearPath = fullfile(directory, subdirName, "nearRT.csv");
    leftFarPath = fullfile(directory, subdirName, "leftFarRT.csv");   % leftFarのファイル名
    rearFarPath = fullfile(directory, subdirName, "rearFarRT.csv");   % rearFarのファイル名

    % 各CSVファイルを読み込んで結合
    if exist(controlPath, 'file') == 2
        control = readtable(controlPath);
        controlTable = [controlTable; control];
    end
    if exist(nearPath, 'file') == 2
        near = readtable(nearPath);
        nearTable = [nearTable; near];
    end
    if exist(leftFarPath, 'file') == 2
        leftFar = readtable(leftFarPath);
        leftFarTable = [leftFarTable; leftFar];
    end
    if exist(rearFarPath, 'file') == 2
        rearFar = readtable(rearFarPath);
        rearFarTable = [rearFarTable; rearFar];
    end
end

% --- データクリーニング ---
verifiedControlTable = rmmissing(controlTable);
missingControlRTRows = controlTable(ismissing(controlTable.RT), :);
verifiedNearTable = rmmissing(nearTable);
missingNearRTRows = nearTable(ismissing(nearTable.RT), :);
verifiedLeftFarTable = rmmissing(leftFarTable); % leftFarのデータ処理
missingLeftFarRTRows = leftFarTable(ismissing(leftFarTable.RT), :);
verifiedRearFarTable = rmmissing(rearFarTable); % rearFarのデータ処理
missingRearFarRTRows = rearFarTable(ismissing(rearFarTable.RT), :);

% % --- PDTRTと偏心度の関係グラフ ---

% labelPos_x = 30.5;
% labelPos_y = 1.35;
% xLimit = [2.5, 45];
% yLimit = [0.2, 1.5];

% % 対照条件
% figure;
% plot(verifiedControlTable.HDegree, verifiedControlTable.RT, 'o', 'MarkerSize', 10);
% xlim(xLimit);
% ylim(yLimit);
% xlabel('偏心度(水平)[°]');
% ylabel('反応時間[s]');
% title('対照条件');
% lsline;
% mdl = fitlm(verifiedControlTable, 'RT~HDegree');
% a_control = mdl.Coefficients.Estimate(2);
% R2_control = mdl.Rsquared.Ordinary;
% text(labelPos_x, labelPos_y + 0.1, ['a = ', num2str(a_control, '%.4f')]);
% text(labelPos_x, labelPos_y, ['R^2 = ', num2str(R2_control, '%.4f')]);
% set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
% fontsize(gcf, 36, 'points')
% saveas(gcf, fullfile('./graphs', 'PDTRT_Degree_C_Graph.png'));

% % 近接条件
% figure;
% plot(verifiedNearTable.HDegree, verifiedNearTable.RT, 'o', 'MarkerSize', 10);
% xlim(xLimit);
% ylim(yLimit);
% xlabel('偏心度(水平)[°]');
% ylabel('反応時間[s]');
% title('近接条件');
% lsline;
% mdl = fitlm(verifiedNearTable, 'RT~HDegree');
% a_near = mdl.Coefficients.Estimate(2);
% R2_near = mdl.Rsquared.Ordinary;
% text(labelPos_x, labelPos_y + 0.1, ['a = ', num2str(a_near, '%.4f')]);
% text(labelPos_x, labelPos_y, ['R^2 = ', num2str(R2_near, '%.4f')]);
% set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
% fontsize(gcf, 36, 'points')
% saveas(gcf, fullfile('./graphs', 'PDTRT_Degree_N_Graph.png'));

% % 左-遠方条件
% figure;
% plot(verifiedLeftFarTable.HDegree, verifiedLeftFarTable.RT, 'o', 'MarkerSize', 10);
% xlim(xLimit);
% ylim(yLimit);
% xlabel('偏心度(水平)[°]');
% ylabel('反応時間[s]');
% lsline;
% title('左-遠方条件');
% mdl = fitlm(verifiedLeftFarTable, 'RT~HDegree');
% a_left_far = mdl.Coefficients.Estimate(2);
% R2_left_far = mdl.Rsquared.Ordinary;
% text(labelPos_x, labelPos_y + 0.1, ['a = ', num2str(a_left_far, '%.4f')]);
% text(labelPos_x, labelPos_y, ['R^2 = ', num2str(R2_left_far, '%.4f')]);
% set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
% fontsize(gcf, 36, 'points')
% saveas(gcf, fullfile('./graphs', 'PDTRT_Degree_LF_Graph.png'));

% % 後-遠方条件
% figure;
% plot(verifiedRearFarTable.HDegree, verifiedRearFarTable.RT, 'o', 'MarkerSize', 10);
% xlim(xLimit);
% ylim(yLimit);
% xlabel('偏心度(水平)[°]');
% ylabel('反応時間[s]');
% lsline;
% title('後-遠方条件');
% mdl = fitlm(verifiedRearFarTable, 'RT~HDegree');
% a_rear_far = mdl.Coefficients.Estimate(2);
% R2_rear_far = mdl.Rsquared.Ordinary;
% text(labelPos_x, labelPos_y + 0.1, ['a = ', num2str(a_rear_far, '%.4f')]);
% text(labelPos_x, labelPos_y, ['R^2 = ', num2str(R2_rear_far, '%.4f')]);
% set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]);
% fontsize(gcf, 36, 'points')
% saveas(gcf, fullfile('./graphs', 'PDTRT_Degree_RF_Graph.png'));

% % --- 見逃し率と偏心度の関係グラフ (2x2 配置 - グリッドなし) ---

% StimulusHDegree = 5.5:2.5:53.0;
% bins = [StimulusHDegree, Inf];

% % グラフの設定
% figure('Name', 'Missing Rate vs Eccentricity (2x2)');
% set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]); % 全画面サイズ
% commonXLim = [0, 40];
% commonYLim = [0, 40];

% % レイアウト調整用パラメータ
% left_margin = 0.06;   % 左端の余白
% bottom_margin = 0.08; % 下端の余白
% gap_x = 0.05;         % 横方向のグラフ間隔
% gap_y = 0.08;         % 縦方向のグラフ間隔
% width = (1 - left_margin * 2 - gap_x) / 2;     % グラフの幅
% height = (1 - bottom_margin * 2 - gap_y) / 2;  % グラフの高さ

% % 配置座標の計算 [left, bottom, width, height]
% pos1 = [left_margin, bottom_margin + height + gap_y, width, height];           % 左上
% pos2 = [left_margin + width + gap_x, bottom_margin + height + gap_y, width, height]; % 右上
% pos3 = [left_margin, bottom_margin, width, height];                            % 左下
% pos4 = [left_margin + width + gap_x, bottom_margin, width, height];            % 右下


% % 1. 対照条件 (左上)
% subplot(2, 2, 1);
% set(gca, 'Position', pos1);
% missCounts = histcounts(missingControlRTRows.HDegree, bins);
% totalCounts = histcounts(controlTable.HDegree, bins);
% missRate = zeros(size(totalCounts));
% valid_indices = totalCounts > 0;
% missRate(valid_indices) = missCounts(valid_indices) ./ totalCounts(valid_indices);
% bar(StimulusHDegree, missRate * 100);
% xlim(commonXLim);
% ylim(commonYLim);
% ylabel('見逃し率[%]');
% title('対照条件');

% % 2. 近接条件 (右上)
% subplot(2, 2, 2);
% set(gca, 'Position', pos2);
% missCounts = histcounts(missingNearRTRows.HDegree, bins);
% totalCounts = histcounts(nearTable.HDegree, bins);
% missRate = zeros(size(totalCounts));
% valid_indices = totalCounts > 0;
% missRate(valid_indices) = missCounts(valid_indices) ./ totalCounts(valid_indices);
% bar(StimulusHDegree, missRate * 100);
% xlim(commonXLim);
% ylim(commonYLim);
% title('近接条件');

% % 3. 左-遠方条件 (左下)
% subplot(2, 2, 3);
% set(gca, 'Position', pos3);
% missCounts = histcounts(missingLeftFarRTRows.HDegree, bins);
% totalCounts = histcounts(leftFarTable.HDegree, bins);
% missRate = zeros(size(totalCounts));
% valid_indices = totalCounts > 0;
% missRate(valid_indices) = missCounts(valid_indices) ./ totalCounts(valid_indices);
% bar(StimulusHDegree, missRate * 100);
% xlim(commonXLim);
% ylim(commonYLim);
% xlabel('偏心度(水平)[°]');
% ylabel('見逃し率[%]');
% title('左-遠方条件');

% % 4. 後-遠方条件 (右下)
% subplot(2, 2, 4);
% set(gca, 'Position', pos4);
% missCounts = histcounts(missingRearFarRTRows.HDegree, bins);
% totalCounts = histcounts(rearFarTable.HDegree, bins);
% missRate = zeros(size(totalCounts));
% valid_indices = totalCounts > 0;
% missRate(valid_indices) = missCounts(valid_indices) ./ totalCounts(valid_indices);
% bar(StimulusHDegree, missRate * 100);
% xlim(commonXLim);
% ylim(commonYLim);
% xlabel('偏心度(水平)[°]');
% title('後-遠方条件');

% % フォントサイズ設定
% fontsize(gcf, 24, 'points') 

% % 保存フォルダがない場合は作成
% if ~exist('./graphs', 'dir')
%     mkdir('./graphs');
% end
% saveas(gcf, fullfile('./graphs', 'PDTMissing_Degree_All_2x2.png'));
% --- 見逃し率と偏心度の関係グラフ (2x2 配置 - 余白さらに拡大版) ---

StimulusHDegree = 5.5:2.5:53.0;
bins = [StimulusHDegree, Inf];

% グラフの設定
figure('Name', 'Missing Rate vs Eccentricity (2x2)');
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0, 1, 1]); % 全画面サイズ
commonXLim = [0, 40];
commonYLim = [0, 40];

% レイアウト調整用パラメータ
left_margin = 0.06;   % 左端の余白
bottom_margin = 0.08; % 下端の余白
gap_x = 0.10;         % ★変更: 横方向の間隔をさらに広げる (0.06 -> 0.10)
gap_y = 0.18;         % ★変更: 縦方向の間隔をさらに広げる (0.14 -> 0.18)

width = (1 - left_margin * 2 - gap_x) / 2;     % グラフの幅
height = (1 - bottom_margin * 2 - gap_y) / 2;  % グラフの高さ

% 配置座標の計算 [left, bottom, width, height]
pos1 = [left_margin, bottom_margin + height + gap_y, width, height];           % 左上
pos2 = [left_margin + width + gap_x, bottom_margin + height + gap_y, width, height]; % 右上
pos3 = [left_margin, bottom_margin, width, height];                            % 左下
pos4 = [left_margin + width + gap_x, bottom_margin, width, height];            % 右下


% 1. 対照条件 (左上)
subplot(2, 2, 1);
set(gca, 'Position', pos1);
missCounts = histcounts(missingControlRTRows.HDegree, bins);
totalCounts = histcounts(controlTable.HDegree, bins);
missRate = zeros(size(totalCounts));
valid_indices = totalCounts > 0;
missRate(valid_indices) = missCounts(valid_indices) ./ totalCounts(valid_indices);
bar(StimulusHDegree, missRate * 100);
xlim(commonXLim);
ylim(commonYLim);
xlabel('偏心度(水平)[°]');
ylabel('見逃し率[%]');
title('対照条件');

% 2. 近接条件 (右上)
subplot(2, 2, 2);
set(gca, 'Position', pos2);
missCounts = histcounts(missingNearRTRows.HDegree, bins);
totalCounts = histcounts(nearTable.HDegree, bins);
missRate = zeros(size(totalCounts));
valid_indices = totalCounts > 0;
missRate(valid_indices) = missCounts(valid_indices) ./ totalCounts(valid_indices);
bar(StimulusHDegree, missRate * 100);
xlim(commonXLim);
ylim(commonYLim);
xlabel('偏心度(水平)[°]');
ylabel('見逃し率[%]');
title('近接条件');

% 3. 左-遠方条件 (左下)
subplot(2, 2, 3);
set(gca, 'Position', pos3);
missCounts = histcounts(missingLeftFarRTRows.HDegree, bins);
totalCounts = histcounts(leftFarTable.HDegree, bins);
missRate = zeros(size(totalCounts));
valid_indices = totalCounts > 0;
missRate(valid_indices) = missCounts(valid_indices) ./ totalCounts(valid_indices);
bar(StimulusHDegree, missRate * 100);
xlim(commonXLim);
ylim(commonYLim);
xlabel('偏心度(水平)[°]');
ylabel('見逃し率[%]');
title('左-遠方条件');

% 4. 後-遠方条件 (右下)
subplot(2, 2, 4);
set(gca, 'Position', pos4);
missCounts = histcounts(missingRearFarRTRows.HDegree, bins);
totalCounts = histcounts(rearFarTable.HDegree, bins);
missRate = zeros(size(totalCounts));
valid_indices = totalCounts > 0;
missRate(valid_indices) = missCounts(valid_indices) ./ totalCounts(valid_indices);
bar(StimulusHDegree, missRate * 100);
xlim(commonXLim);
ylim(commonYLim);
xlabel('偏心度(水平)[°]');
ylabel('見逃し率[%]');
title('後-遠方条件');

% フォントサイズ設定
fontsize(gcf, 24, 'points') 

% 保存フォルダがない場合は作成
if ~exist('./graphs', 'dir')
    mkdir('./graphs');
end
saveas(gcf, fullfile('./graphs', 'PDTMissing_Degree_All_2x2.png'));