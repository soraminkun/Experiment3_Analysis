import pandas as pd
import functions
import numpy as np
import glob
import os
import shutil
import json


def RT(subject: str):
    # --- 1. meta.json から sessionphase を取得 ---
    meta_path = os.path.join("./data", subject, "meta.json")

    # 修正箇所: 変数名を meta_path に修正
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
    # FirstHalf なら First、SecondHalf なら Second フォルダへ
    if session_phase == "FirstHalf":
        root_save_dir = "./ProcessedData_First"
    elif session_phase == "SecondHalf":
        root_save_dir = "./ProcessedData_Second"
    else:
        root_save_dir = "./ProcessedData_Other"

    # 保存先ディレクトリの存在確認（既に処理済みならスキップ）
    save_dir = os.path.join(root_save_dir, subject)
    if os.path.exists(save_dir):
        print(f"Already processed: {subject} in {root_save_dir} - Skipping...")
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
    frontFar = []
    rearFar = []

    for data in all_data:
        # 修正指示に基づき frontFar を使用
        control_data = data.query("mode == 0")
        near_data = data.query("mode == 1")
        front_far_data = data.query("mode == 2")
        rear_far_data = data.query("mode == 3")

        # functions.getRT を使用して反応時間を取得
        control += functions.getRT(control_data)
        near += functions.getRT(near_data)
        frontFar += functions.getRT(front_far_data)
        rearFar += functions.getRT(rear_far_data)

    # --- 5. 被験者ごとの集計結果を表示 (ご要望の形式) ---
    print(f"--- Results for {subject} ({session_phase}) ---")
    print("Control:", len(control))
    print("Near:", len(near))
    print("FrontFar:", len(frontFar))
    print("RearFar:", len(rearFar))
    print("ControlMiss:", len([x for x in control if x["RT"] is None]))
    print("NearMiss:", len([x for x in near if x["RT"] is None]))
    print("FrontFarMiss:", len([x for x in frontFar if x["RT"] is None]))
    print("RearFarMiss:", len([x for x in rearFar if x["RT"] is None]))
    print("------------------------------------------")

    # --- 6. 出力先ディレクトリの作成とファイル保存 ---
    os.makedirs(save_dir, exist_ok=True)
    shutil.copy(meta_path, os.path.join(save_dir, "meta.json"))

    dfs = [
        (control, "controlRT.csv"),
        (near, "nearRT.csv"),
        (frontFar, "frontFarRT.csv"),
        (rearFar, "rearFarRT.csv"),
    ]

    for data_list, filename in dfs:
        pd.DataFrame(
            {
                "RT": [x["RT"] for x in data_list],
                "HDegree": [x["HDegree"] for x in data_list],
                "VDegree": [x["VDegree"] for x in data_list],
                "GazeValid": [x["GazeValid"] for x in data_list],
            }
        ).to_csv(os.path.join(save_dir, filename), index=False)

    print(f"Saved processed data to: {save_dir}\n")


def main():
    data_root = "./data"

    if not os.path.exists(data_root):
        print(f"Error: Directory '{data_root}' not found.")
        return

    # dataフォルダ内の全フォルダをループ対象にする
    subjects = [
        d
        for d in os.listdir(data_root)
        if os.path.isdir(os.path.join(data_root, d)) and not d.startswith(".")
    ]

    print(f"Found {len(subjects)} directories. Starting processing...\n")

    for subject in subjects:
        RT(subject)

    print("All tasks finished.")


if __name__ == "__main__":
    main()
