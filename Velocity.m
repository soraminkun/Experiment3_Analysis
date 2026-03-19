% Velocityのクラス
classdef Velocity
    properties
        name
        control
        near
        frontFar
        rearFar
    end
    
    methods
        % コンストラクタ
        function obj = Velocity(name,control, near, frontFar, rearFar)
            if nargin == 5
                obj.name = name;
                obj.control = rmmissing(control{:, 1});
                obj.near = rmmissing(near{:, 1});
                obj.frontFar = rmmissing(frontFar{:, 1});
                obj.rearFar = rmmissing(rearFar{:, 1});
            else
                error('Arguments required');
            end
        end

        % データ追加
        function obj = addData(obj,control, near, frontFar, rearFar)
            obj.control = [obj.control; rmmissing(control{:, 1})];
            obj.near = [obj.near; rmmissing(near{:, 1})];
            obj.frontFar = [obj.frontFar; rmmissing(frontFar{:, 1})];
            obj.rearFar = [obj.rearFar; rmmissing(rearFar{:, 1})];
        end

        % 中央値取得
        function [cM, nM, ffM, rfM] = getMedians(obj)
            cM = median(obj.control);
            nM = median(obj.near);
            ffM = median(obj.frontFar);
            rfM = median(obj.rearFar);
        end

        % 四分位範囲(Q1, Q3)取得
        function [cQ, nQ, ffQ, rfQ] = getQuantiles(obj)
            cQ = quantile(obj.control, [0.25 0.75]);
            nQ = quantile(obj.near, [0.25 0.75]);
            ffQ = quantile(obj.frontFar, [0.25 0.75]);
            rfQ = quantile(obj.rearFar, [0.25 0.75]);
        end
        
        % ★★★ 追加: IQR取得 (Leveneグラフ用) ★★★
        function [cIQR, nIQR, ffIQR, rfIQR] = getIQRs(obj)
            cQ = quantile(obj.control, [0.25 0.75]);
            nQ = quantile(obj.near, [0.25 0.75]);
            ffQ = quantile(obj.frontFar, [0.25 0.75]);
            rfQ = quantile(obj.rearFar, [0.25 0.75]);
            
            cIQR = cQ(2) - cQ(1);
            nIQR = nQ(2) - nQ(1);
            ffIQR = ffQ(2) - ffQ(1);
            rfIQR = rfQ(2) - rfQ(1);
        end

        % -----------------------------------------------------------------
        % 統計検定メソッド
        % -----------------------------------------------------------------

        % 1. クラスカル・ウォリス検定
        function P = kruskalwallis(obj, verbose)
            if nargin < 2, verbose = true; end
            
            dataList = {obj.control, obj.near, obj.frontFar, obj.rearFar};
            maxLen = max(cellfun(@length, dataList));
            mat = nan(maxLen, 4);
            for k=1:4, mat(1:length(dataList{k}), k) = dataList{k}; end
            
            [P, tbl, ~] = kruskalwallis(mat, [], 'off');
            
            if verbose
                disp("クラスカル・ウォリス検定 (Kruskal-Wallis)--------------");
                disp(obj.name);
                fprintf('  Chi-sq = %.4f, df = %d, p = %.5e\n', tbl{2,5}, tbl{2,3}, P);
                disp("---------------------");
            end
        end

        % 2. シャピロ・ウィルク検定
        function swtest(obj, verbose)
            if nargin < 2, verbose = true; end
            import swtest.*;
            
            if verbose
                disp("シャピロ・ウィルク検定 (Shapiro-Wilk)--------------");
                disp(obj.name);
            end
            
            dataList = {obj.control, obj.near, obj.frontFar, obj.rearFar};
            names = {'Control', 'Near', 'FrontFar', 'RearFar'};
            
            for k=1:4
                [~, p, w] = swtest(dataList{k});
                if verbose
                    fprintf('  %-10s: W = %.4f, p = %.5e\n', names{k}, w, p);
                end
            end
            if verbose, disp("---------------------"); end
        end

        % 3. ウィルコクソンの順位和検定
        function p_values_struct = ranksum(obj, verbose)
            if nargin < 2, verbose = true; end
            if verbose
                disp("多重比較 (Wilcoxon rank sum)--------------");
                disp(obj.name);
            end

            pairs = {
                'Control_vs_Near',      obj.control, obj.near;
                'Control_vs_FrontFar',  obj.control, obj.frontFar;
                'Control_vs_RearFar',   obj.control, obj.rearFar;
                'Near_vs_FrontFar',     obj.near,    obj.frontFar;
                'Near_vs_RearFar',      obj.near,    obj.rearFar;
                'FrontFar_vs_RearFar',  obj.frontFar, obj.rearFar;
            };
            
            p_values_struct = struct();
            for i = 1:size(pairs, 1)
                pName = pairs{i, 1};
                [p, ~, stats] = ranksum(pairs{i, 2}, pairs{i, 3});
                p_values_struct.(pName) = p;
                if verbose
                    fprintf('  %-20s: Z = %.4f, p = %.5e\n', pName, stats.zval, p);
                end
            end
            if verbose, disp("---------------------"); end
        end

        % 4. Levene検定 (LeveneAbsolute)
        function P = levenetest(obj, verbose)
            if nargin < 2, verbose = true; end

            dataList = {obj.control, obj.near, obj.frontFar, obj.rearFar};
            maxLen = max(cellfun(@length, dataList));
            mat = nan(maxLen, 4);
            for k=1:4, mat(1:length(dataList{k}), k) = dataList{k}; end
            
            % LeveneAbsolute (平均ベース)
            [P, stats] = vartestn(mat, 'TestType', 'BrownForsythe', 'Display', 'off');
            
            if verbose
                disp("Levene検定 (Test for Homogeneity of Variances)--------------");
                disp(obj.name);
                if isfield(stats, 'fstat')
                   if isfield(stats, 'df1'), d1=stats.df1; d2=stats.df2;
                   elseif isfield(stats, 'df'), d1=stats.df(1); d2=stats.df(2);
                   else, d1=NaN; d2=NaN; end
                   fprintf('  F(%d, %d) = %.4f, p = %.5e\n', d1, d2, stats.fstat, P);
                else
                   fprintf('  p = %.5e\n', P);
                end
                disp("---------------------");
            end
        end

        % 5. 分散の多重比較 (LeveneAbsolute)
        function p_values_struct = pairwise_levene(obj, verbose)
            if nargin < 2, verbose = true; end
            if verbose
                disp("分散の多重比較 (Pairwise Levene test)--------------");
                disp(obj.name);
            end

            pairs = {
                'Control_vs_Near',      obj.control, obj.near;
                'Control_vs_FrontFar',  obj.control, obj.frontFar;
                'Control_vs_RearFar',   obj.control, obj.rearFar;
                'Near_vs_FrontFar',     obj.near,    obj.frontFar;
                'Near_vs_RearFar',      obj.near,    obj.rearFar;
                'FrontFar_vs_RearFar',  obj.frontFar, obj.rearFar;
            };
            
            p_values_struct = struct();
            for i = 1:size(pairs, 1)
                pName = pairs{i, 1};
                g1 = pairs{i, 2}; g2 = pairs{i, 3};
                maxN = max(length(g1), length(g2));
                mat = [[g1; nan(maxN-length(g1),1)], [g2; nan(maxN-length(g2),1)]];
                
                % LeveneAbsolute (平均ベース)
                [p, stats] = vartestn(mat, 'TestType', 'BrownForsythe', 'Display', 'off');
                p_values_struct.(pName) = p;
                
                if verbose
                    if isfield(stats, 'df2'), d2=stats.df2;
                    elseif isfield(stats, 'df'), d2=stats.df(2);
                    else, d2=NaN; end
                    fprintf('  %-20s: F(1, %d) = %.4f, p = %.5e\n', pName, d2, stats.fstat, p);
                end
            end
            if verbose, disp("---------------------"); end
        end
    end
end