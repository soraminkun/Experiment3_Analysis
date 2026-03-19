import pandas as pd
import numpy as np


def getStimulusShowTimes(data: pd.DataFrame):
    count = 0
    for index in range(1, len(data)):
        row = data.iloc[index]
        prev = data.iloc[index - 1]
        if prev["ShowStimulus"] == 0 and row["ShowStimulus"] == 1:
            count += 1

    return count


# 外れ値除去　四分位範囲(IQR)を使用
# https://bellcurve.jp/statistics/course/5222.html
def removeOutlier(data: list):
    data = np.array(data)
    q1 = np.percentile(data, 25)
    q3 = np.percentile(data, 75)
    iqr = q3 - q1
    lower_bound = q1 - (iqr * 1.5)
    upper_bound = q3 + (iqr * 1.5)
    return [x for x in data if x >= lower_bound and x <= upper_bound]


def getRT(data: pd.DataFrame):
    initialIndex = 1
    show = False
    totalShows = 0
    returnData = []
    wallOrNone = 0
    fixation = 0
    for index in range(1, len(data)):
        row = data.iloc[index]
        prev = data.iloc[index - 1]
        time = row["RealTime"] - data.iloc[initialIndex]["RealTime"]
        if prev["ShowStimulus"] == 0 and row["ShowStimulus"] == 1:
            fixation = 0
            wallOrNone = 0
            # 1秒前のデータを取得
            oneSecondBeforeIndex = index - 1
            for i in range(index, 0, -1):
                if data.iloc[i]["RealTime"] < data.iloc[index]["RealTime"] - 1:
                    oneSecondBeforeIndex = i
                    break
            # 2秒後のデータを取得
            oneSecondAfterIndex = index + 1
            for i in range(index, len(data)):
                if data.iloc[i]["RealTime"] > data.iloc[index]["RealTime"] + 2:
                    oneSecondAfterIndex = i
                    break
            # 1秒前から3秒後までの個視点の割合を取得
            for i in range(oneSecondBeforeIndex, oneSecondAfterIndex):
                if (
                    data.iloc[i]["LookingObject"] == "Fixation"
                    and data.iloc[i]["GazeRay_IsValid"] == 1
                ):
                    fixation += 1
                elif data.iloc[i]["GazeRay_IsValid"] == 1:
                    wallOrNone += 1
            totalShows += 1
            initialIndex = index
            show = True
            returnData.append(
                {
                    "RT": None,
                    "HDegree": row["StimulusHorizontalDegree"],
                    "VDegree": row["StimulusVerticalDegree"],
                    "GazeValid": 1 if fixation > wallOrNone else 0,
                }
            )
        if show and (
            (prev["IsRightButtonPressed"] == 0 and row["IsRightButtonPressed"] == 1)
            or (prev["IsLeftButtonPressed"] == 0 and row["IsLeftButtonPressed"] == 1)
        ):
            if time < 2.0 and time > 0.2:
                returnData[-1]["RT"] = time

            show = False

    return returnData


def getVelocity(data: pd.DataFrame):
    data = data.query("mode != -1")
    initialIndex = 0
    control = []
    near = []
    frontFar = []
    rearFar = []
    for index in range(1, len(data)):
        row = data.iloc[index]
        prev = data.iloc[index - 1]
        if prev["StimulusOff"] == 1 and row["StimulusOff"] == 1:
            continue
        elif prev["StimulusOff"] == 1 and row["StimulusOff"] == 0:
            initialIndex = index
        elif prev["isAsking"] == 0 and row["isAsking"] == 1:
            initialIndex = index
        elif (
            prev["isAsking"] != row["isAsking"]
            or prev["StimulusOff"] != row["StimulusOff"]
        ):
            # sum = 0
            # for j in range(initialIndex, index):
            #     sum += data.iloc[j]["speed"]
            print(index - initialIndex)
            # meanVelocity = sum / (index - initialIndex)

            meanVelocity = data.iloc[initialIndex:index]["speed"].mean()
            if index - initialIndex >= 50:
                if prev["mode"] == 0:
                    control.append(meanVelocity)
                elif prev["mode"] == 1:
                    near.append(meanVelocity)
                elif prev["mode"] == 2:
                    frontFar.append(meanVelocity)
                elif prev["mode"] == 3:
                    rearFar.append(meanVelocity)
            initialIndex = index

    return control, near, frontFar, rearFar