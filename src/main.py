import json
from rapidocr import RapidOCR

# 初始化引擎
engine = RapidOCR()

# 传入本地图片路径
img_path = "test.png"
result = engine(img_path)

# 生成带识别框的可视化结果图
result.vis("vis_result.jpg")

# 获取识别结果（此时它是一个列表）
json_data = result.to_json()

# 使用 json.dump 直接将列表保存为标准的 JSON 文件
with open("ocr_result.json", "w", encoding="utf-8") as f:
    # json.dump 会自动处理列表到 JSON 字符串的转换
    # ensure_ascii=False 保证中文正常显示，indent=2 让 JSON 带有缩进更易读
    json.dump(json_data, f, ensure_ascii=False, indent=2)

print("✅ 识别结果已成功保存到 ocr_result.json")