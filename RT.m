% PDTRTのクラス
classdef RT
    properties
        name

        control
        near
        frontFar
        rearFar

        controlMiss
        nearMiss
        frontFarMiss
        rearFarMiss

        dataNumControl
        dataNumNear
        dataNumFrontFar
        dataNumRearFar
    end
    
    methods
        % コンストラクタ
        function obj = RT(name, control, near, frontFar, rearFar)
            % 引数のバリデーション
            if nargin == 5
                obj.name = name;

                obj.dataNumControl = height(control);
                obj.dataNumNear = height(near);
                obj.dataNumFrontFar = height(frontFar);
                obj.dataNumRearFar = height(rearFar);

                % 刺激の見逃し率計算
                obj.controlMiss = (obj.dataNumControl - length(rmmissing(control{:, 1})));
                obj.nearMiss = (obj.dataNumNear - length(rmmissing(near{:, 1})));
                obj.frontFarMiss = (obj.dataNumFrontFar - length(rmmissing(frontFar{:, 1})));
                obj.rearFarMiss = (obj.dataNumRearFar - length(rmmissing(rearFar{:, 1})));

                % 未反応をフィルタリング
                obj.control = rmmissing(control{:, 1});
                obj.near = rmmissing(near{:, 1});
                obj.frontFar = rmmissing(frontFar{:, 1});
                obj.rearFar = rmmissing(rearFar{:, 1});
            else
                error('Arguments for control, near, frontFar, and rearFar are required');
            end
        end

        % データの追加 データ集計用
        function obj = addData(obj, control, near, frontFar, rearFar)
            % 見逃し数を加算
            obj.controlMiss = obj.controlMiss + (height(control) - length(rmmissing(control{:, 1})));
            obj.nearMiss = obj.nearMiss + (height(near) - length(rmmissing(near{:, 1})));
            obj.frontFarMiss = obj.frontFarMiss + (height(frontFar) - length(rmmissing(frontFar{:, 1})));
            obj.rearFarMiss = obj.rearFarMiss + (height(rearFar) - length(rmmissing(rearFar{:, 1})));

            % データを結合
            obj.control = [obj.control; rmmissing(control{:, 1})];
            obj.near = [obj.near; rmmissing(near{:, 1})];
            obj.frontFar = [obj.frontFar; rmmissing(frontFar{:, 1})];
            obj.rearFar = [obj.rearFar; rmmissing(rearFar{:, 1})];

            % データ総数を加算
            obj.dataNumControl = obj.dataNumControl + height(control);
            obj.dataNumNear = obj.dataNumNear + height(near);
            obj.dataNumFrontFar = obj.dataNumFrontFar + height(frontFar);
            obj.dataNumRearFar = obj.dataNumRearFar + height(rearFar);
        end

        % 各条件の見逃し率取得
        function [cRate, nRate, ffRate, rfRate] = getMissingRate(obj)
            cRate = obj.controlMiss / obj.dataNumControl;
            nRate = obj.nearMiss / obj.dataNumNear;
            ffRate = obj.frontFarMiss / obj.dataNumFrontFar;
            rfRate = obj.rearFarMiss / obj.dataNumRearFar;
        end

        % 中央値取得
        function [cMedian, nMedian, ffMedian, rfMedian] = getMedians(obj)
            cMedian = median(obj.control);
            nMedian = median(obj.near);
            ffMedian = median(obj.frontFar);
            rfMedian = median(obj.rearFar);
        end

        % 四分位範囲を上限値と下限値で取得
        function [cQ, nQ, ffQ, rfQ] = getQuantiles(obj)
            cQ = quantile(obj.control, [0.25 0.75]);
            nQ = quantile(obj.near, [0.25 0.75]);
            ffQ = quantile(obj.frontFar, [0.25 0.75]);
            rfQ = quantile(obj.rearFar, [0.25 0.75]);
        end

        % 四分位範囲を値で取得
        function [cErr, nErr, ffErr, rfErr] = getQuantilesError(obj)
            quantiles = {quantile(obj.control, [0.25 0.75]), quantile(obj.near, [0.25 0.75]), quantile(obj.frontFar, [0.25 0.75]),quantile(obj.rearFar, [0.25 0.75])};
            errors = cellfun(@(q) q(2) - q(1), quantiles);
            cErr = errors(1); nErr = errors(2); ffErr = errors(3); rfErr = errors(4);
        end


        % クラスカルワリス検定
        function subject_p = kruskalwallis(obj)
            data_list = {obj.control, obj.near, obj.frontFar, obj.rearFar};
            max_len = max(cellfun(@length, data_list));
            
            padded_array = nan(max_len, 4);
            for i = 1:4
                data = data_list{i};
                padded_array(1:length(data), i) = data;
            end
            
            group_names = {'Control','Near','FrontFar','RearFar'};
            [subject_p, subject_tbl, ~] = kruskalwallis(padded_array, group_names, 'off');
            
            disp("クラスカル・ウォリス検定--------------");
            disp(obj.name);
            % subject_tblの構造: 2行目の3列目がdf, 5列目がChi-sq
            chi_sq = subject_tbl{2, 5};
            df = subject_tbl{2, 3};
            
            % 統計量(Chi-sq)と自由度(df)を表示
            fprintf('  Chi-sq = %.4f, df = %d, p = %.5e\n', chi_sq, df, subject_p);
            disp("---------------------");
        end
        
        % シャピロウィルク検定（変更なし）
        function [cP, nP, ffP, rfP] = swtest(obj)
            import swtest.*; 
            [~, cP] = swtest(obj.control);
            [~, nP] = swtest(obj.near);
            [~, ffP] = swtest(obj.frontFar);
            [~, rfP] = swtest(obj.rearFar);
        end


        % 多重比較 ウィルコクソンの順位和検定 (統計量ZとWを表示するように変更)
        function p_values = ranksum(obj)
            disp("多重比較 (Wilcoxon rank sum test)--------------");
            disp(obj.name);
            
            data = {obj.control, obj.near, obj.frontFar, obj.rearFar};
            names = {'Control', 'Near', 'FrontFar', 'RearFar'};
            num_groups = length(data);
            p_values = struct();
            
            % ボンフェローニ補正などの目安として比較回数を表示（必要であれば）
            % n_comparisons = nchoosek(num_groups, 2); 

            for i = 1:num_groups
                for j = i+1:num_groups
                    group1 = data{i};
                    group2 = data{j};
                    name1 = names{i};
                    name2 = names{j};
                    
                    field_name = [name1, '_vs_', name2];
                    
                    if isempty(group1) || isempty(group2)
                        p = NaN;
                        fprintf('%s vs %s: Data insufficient\n', name1, name2);
                    else
                        % stats構造体を取得 (zval: Z統計量, ranksum: 順位和)
                        [p, ~, stats] = ranksum(group1, group2);
                        
                        % 統計量を出力
                        % zval: 正規近似Z値
                        % ranksum: 小さい方のサンプルの順位和 W (またはU統計量に関連)
                        fprintf('%s vs %s: Z = %.4f, W = %.1f, p-value = %e\n', ...
                            name1, name2, stats.zval, stats.ranksum, p);
                    end
                    p_values.(field_name) = p;
                end
            end
            disp("---------------------");
        end

        % 別のRTオブジェクト（他セッション）と条件ごとに比較検定
        function p_values = compareWith(obj, other)
            disp(['セッション間比較検定 (Wilcoxon rank sum): ', obj.name, ' vs ', other.name]);
            
            p_values = struct();
            
            % 対照条件
            [p_values.control, ~, stats_c] = ranksum(obj.control, other.control);
            fprintf('  Control: p = %.5e, Z = %.4f\n', p_values.control, stats_c.zval);
            
            % 近接条件
            [p_values.near, ~, stats_n] = ranksum(obj.near, other.near);
            fprintf('  Near:    p = %.5e, Z = %.4f\n', p_values.near, stats_n.zval);
            
            % 前-遠方条件
            [p_values.frontFar, ~, stats_ff] = ranksum(obj.frontFar, other.frontFar);
            fprintf('  FrontFar:p = %.5e, Z = %.4f\n', p_values.frontFar, stats_ff.zval);
            
            % 後-遠方条件
            [p_values.rearFar, ~, stats_rf] = ranksum(obj.rearFar, other.rearFar);
            fprintf('  RearFar: p = %.5e, Z = %.4f\n', p_values.rearFar, stats_rf.zval);
            
            disp('------------------------------------------');
        end

    end
end