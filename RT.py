import pandas as pd
import functions
import numpy as np
from scipy.stats import mannwhitneyu
from scipy.stats import shapiro
import matplotlib.pyplot as plt
from sklearn.linear_model import LinearRegression
import glob
import os
import shutil


def RT(subject: str):
    csvFiles = glob.glob("./data/" + subject + "/*.csv")

    AllData = []
    for csvFile in csvFiles:
        df = pd.read_csv(csvFile)
        AllData.append(df)

    print(len(AllData))
    control = []
    near = []
    frontFar = []
    rearFar = []

    for data in AllData:
        controlData = data.query("mode == 0")
        nearData = data.query("mode == 1")
        frontFarData = data.query("mode == 2")
        rearFarData = data.query("mode == 3")

        control += functions.getRT(controlData)
        near += functions.getRT(nearData)
        frontFar += functions.getRT(frontFarData)
        rearFar += functions.getRT(rearFarData)

    print("Control:", len(control))
    print("Near:", len(near))
    print("FrontFar:", len(frontFar))
    print("RearFar:", len(rearFar))
    print("ControlMiss:", len([x for x in control if x["RT"] is None]))
    print("NearMiss:", len([x for x in near if x["RT"] is None]))
    print("FrontFarMiss:", len([x for x in frontFar if x["RT"] is None]))
    print("RearFarMiss:", len([x for x in rearFar if x["RT"] is None]))

    # CSVに出力するためのデータフレームを作成
    # ディレクトリが存在しない場合のみ作成
    if not os.path.exists("./processedData/" + subject):
        os.makedirs("./processedData/" + subject)

    shutil.copy(
        "./data/" + subject + "/meta.json", "./processedData/" + subject + "/meta.json"
    )

    pd.DataFrame(
        {
            "RT": [x["RT"] for x in control],
            "HDegree": [x["HDegree"] for x in control],
            "VDegree": [x["VDegree"] for x in control],
            "GazeValid": [x["GazeValid"] for x in control],
        }
    ).to_csv("./processedData/" + subject + "/controlRT.csv", index=False)
    pd.DataFrame(
        {
            "RT": [x["RT"] for x in near],
            "HDegree": [x["HDegree"] for x in near],
            "VDegree": [x["VDegree"] for x in near],
            "GazeValid": [x["GazeValid"] for x in near],
        }
    ).to_csv("./processedData/" + subject + "/nearRT.csv", index=False)
    pd.DataFrame(
        {
            "RT": [x["RT"] for x in frontFar],
            "HDegree": [x["HDegree"] for x in frontFar],
            "VDegree": [x["VDegree"] for x in frontFar],
            "GazeValid": [x["GazeValid"] for x in frontFar],
        }
    ).to_csv("./processedData/" + subject + "/frontFarRT.csv", index=False)
    pd.DataFrame(
        {
            "RT": [x["RT"] for x in rearFar],
            "HDegree": [x["HDegree"] for x in rearFar],
            "VDegree": [x["VDegree"] for x in rearFar],
            "GazeValid": [x["GazeValid"] for x in rearFar],
        }
    ).to_csv("./processedData/" + subject + "/rearFarRT.csv", index=False)


def main():
    # 1被験者のデータを処理
    subject = "subjectL"
    RT(subject)

if __name__ == "__main__":
    main()