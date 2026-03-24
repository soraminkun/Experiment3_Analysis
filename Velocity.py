import pandas as pd
import functions
import numpy as np
import glob
import os
import shutil
import json


def Velocity(subject: str):
    # --- 1. meta.json から sessionphase を取得 ---
    meta_path = os.path.join("./data", subject, "meta.json")

    if not os.path.exists(meta_path):
        print(f"Skip {subject}: meta.json not found.")
        return

    try:
        with open(meta_path, "r", encoding="utf-8") as f:
            meta_data = json.load(f)
        session_phase = meta_data.get("sessionphase", "")
    except Exception as e:
        print(f"Error reading meta.json for {subject}: {e}")
        return

    # --- 2. sessionphase に基づいてルート保存フォルダを決定 ---
    if session_phase == "FirstHalf":
        root_save_dir = "./ProcessedData_First"
    elif session_phase == "SecondHalf":
        root_save_dir = "./ProcessedData_Second"
    else:
        root_save_dir = "./ProcessedData_Other"

    # 保存先ディレクトリのパス
    save_dir = os.path.join(root_save_dir, subject)

    # --- 修正点: フォルダの有無ではなく、特定のVelocityファイルがあるかを確認 ---
    # これにより RT.py でフォルダが作成済みでも、Velocityファイルがなければ実行されます
    check_file = os.path.join(save_dir, "controlVelocity.csv")
    if os.path.exists(check_file):
        print(
            f"Already processed (Velocity): {subject} in {root_save_dir} - Skipping..."
        )
        return

    # --- 3. データの読み込み ---
    csv_files = glob.glob(os.path.join("./data", subject, "*.csv"))
    if not csv_files:
        print(f"No CSV files found in {subject}. Skipping...")
        return

    all_data = []
    for csv_file in csv_files:
        df = pd.read_csv(csv_file)
        all_data.append(df)

    # --- 4. 解析処理 ---
    control = []
    near = []
    frontFar = []  # leftFar から変更
    rearFar = []

    for data in all_data:
        # functions.getVelocity から受け取る (内部で left -> front になっている前提)
        [controlData, nearData, frontFarData, rearFarData] = functions.getVelocity(data)
        control += controlData
        near += nearData
        frontFar += frontFarData
        rearFar += rearFarData

    # --- 5. 集計結果の表示 ---
    print(f"--- Results for {subject} ({session_phase}) ---")
    print("Control:", len(control))
    print("Near:", len(near))
    print("FrontFar:", len(frontFar))
    print("RearFar:", len(rearFar))
    print("------------------------------------------")

    # --- 6. 出力先ディレクトリの作成（既存でもOK）と保存 ---
    os.makedirs(save_dir, exist_ok=True)
    # meta.json が未コピーの場合に備えてコピーを実行
    if not os.path.exists(os.path.join(save_dir, "meta.json")):
        shutil.copy(meta_path, os.path.join(save_dir, "meta.json"))

    # 各条件の CSV 出力
    pd.DataFrame({"Velocity": control}).to_csv(
        os.path.join(save_dir, "controlVelocity.csv"), index=False
    )
    pd.DataFrame({"Velocity": near}).to_csv(
        os.path.join(save_dir, "nearVelocity.csv"), index=False
    )
    pd.DataFrame({"Velocity": frontFar}).to_csv(
        os.path.join(save_dir, "frontFarVelocity.csv"), index=False
    )
    pd.DataFrame({"Velocity": rearFar}).to_csv(
        os.path.join(save_dir, "rearFarVelocity.csv"), index=False
    )

    print(f"Saved velocity data to: {save_dir}\n")


def main():
    data_root = "./data"

    if not os.path.exists(data_root):
        print(f"Error: Directory '{data_root}' not found.")
        return

    # dataフォルダ内の全フォルダをスキャン
    subjects = [
        d
        for d in os.listdir(data_root)
        if os.path.isdir(os.path.join(data_root, d)) and not d.startswith(".")
    ]

    print(f"Found {len(subjects)} directories. Starting Velocity processing...\n")

    for subject in subjects:
        Velocity(subject)

    print("All tasks finished.")


if __name__ == "__main__":
    main()
