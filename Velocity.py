import pandas as pd
import functions  # 注意: この 'functions.py' ファイルの getVelocity 関数も修正が必要です
import numpy as np
from scipy.stats import mannwhitneyu
from scipy.stats import shapiro
import matplotlib.pyplot as plt
from sklearn.linear_model import LinearRegression
import glob
import os
import shutil


def Velocity(subject: str):
    # データの読み込み
    csvFiles = glob.glob("./data/" + subject + "/*.csv")

    AllData = []
    for csvFile in csvFiles:
        df = pd.read_csv(csvFile)
        AllData.append(df)

    # 1. リストを4条件に変更
    control = []
    near = []
    leftFar = []
    rearFar = []

    for data in AllData:
        # 2. functions.getVelocity から受け取る変数を4つに変更
        [controlData, nearData, leftFarData, rearFarData] = functions.getVelocity(data)
        control += controlData
        near += nearData
        leftFar += leftFarData
        rearFar += rearFarData

    # CSVに出力するためのデータフレームを作成
    # ディレクトリが存在しない場合のみ作成
    if not os.path.exists("./processedData/" + subject):
        os.makedirs("./processedData/" + subject)

    shutil.copy(
        "./data/" + subject + "/meta.json",
        "./processedData/" + subject + "/meta.json",
    )

    # 3. CSV出力を4条件に変更
    pd.DataFrame(
        {
            "Velocity": control,
        }
    ).to_csv("./processedData/" + subject + "/controlVelocity.csv", index=False)
    pd.DataFrame(
        {
            "Velocity": near,
        }
    ).to_csv("./processedData/" + subject + "/nearVelocity.csv", index=False)
    pd.DataFrame(
        {
            "Velocity": leftFar,
        }
    ).to_csv("./processedData/" + subject + "/leftFarVelocity.csv", index=False)
    pd.DataFrame(
        {
            "Velocity": rearFar,
        }
    ).to_csv("./processedData/" + subject + "/rearFarVelocity.csv", index=False)

    # 4. コメントアウトされている統計処理も4条件に合わせて修正
    # # 正規性の検定
    # # Shapiro-Wilk検定
    # C_w, C_p = shapiro(control)
    # N_w, N_p = shapiro(near)
    # LF_w, LF_p = shapiro(leftFar)
    # RF_w, RF_p = shapiro(rearFar)

    # print("正規性(対照):p=", C_p)
    # print("正規性(近傍):p=", N_p)
    # print("正規性(左遠方):p=", LF_p)
    # print("正規性(後方遠方):p=", RF_p)

    # #  Wilcoxonの順位和検定 (4条件での全ペア比較の例)
    # CN_wil_all, CN_p_all = mannwhitneyu(control, near, method="exact")
    # CLF_wil_all, CLF_p_all = mannwhitneyu(control, leftFar, method="exact")
    # CRF_wil_all, CRF_p_all = mannwhitneyu(control, rearFar, method="exact")
    # NLF_wil_all, NLF_p_all = mannwhitneyu(near, leftFar, method="exact")
    # NRF_wil_all, NRF_p_all = mannwhitneyu(near, rearFar, method="exact")
    # LFRF_wil_all, LFRF_p_all = mannwhitneyu(leftFar, rearFar, method="exact")

    # print("対照:近接", CN_p_all)
    # print("対照:左遠方", CLF_p_all)
    # print("対照:後方遠方", CRF_p_all)
    # print("近接:左遠方", NLF_p_all)
    # print("近接:後方遠方", NRF_p_all)
    # print("左遠方:後方遠方", LFRF_p_all)


# 1被験者のデータを処理
# subject = "subjectD"
# Velocity(subject)

# 全員のデータを処理
search_path = os.path.join(".", "data", "*subject*")
directories = glob.glob(search_path)

# ディレクトリ名のリストを取得
directory_names = [os.path.basename(directory) for directory in directories]

# print(directory_names)
for subject in directory_names:
    Velocity(subject)
    print("finish ", subject)
