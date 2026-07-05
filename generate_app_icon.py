#!/usr/bin/env python3
"""
为 RPGGame 生成 iOS App Icon 套装（light / dark / tinted）。
使用 Pillow 绘制，无需外部图片资源。
"""

import json
import os
from PIL import Image, ImageDraw, ImageFilter

OUTPUT_DIR = "/Users/yangzhuo/RPGGame_iOS/RPGGame/RPGGame/Assets.xcassets/AppIcon.appiconset"
SIZE = 1024


def rounded_rect_mask(size, radius_ratio=0.22):
    """创建 iOS 图标圆角蒙版。"""
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    radius = int(size * radius_ratio)
    draw.rounded_rectangle([0, 0, size, size], radius=radius, fill=255)
    return mask


def draw_gradient_bg(draw, size, color_top, color_bottom):
    """从顶部到底部绘制线性渐变背景。"""
    for y in range(size):
        ratio = y / size
        r = int(color_top[0] + (color_bottom[0] - color_top[0]) * ratio)
        g = int(color_top[1] + (color_bottom[1] - color_top[1]) * ratio)
        b = int(color_top[2] + (color_bottom[2] - color_top[2]) * ratio)
        draw.line([(0, y), (size, y)], fill=(r, g, b))


def draw_sword(draw, cx, cy, scale, blade_color, hilt_color,
               grip_color=None, gem_color=None, glow_color=None):
    """绘制一把风格化的剑。"""
    grip_color = grip_color or (101, 67, 33)
    gem_color = gem_color or (255, 215, 0)

    # 剑刃
    blade_w = int(70 * scale)
    blade_h = int(340 * scale)
    blade_top = cy - int(160 * scale)
    blade_bottom = cy + int(60 * scale)

    # 剑刃多边形（尖头）
    blade_points = [
        (cx, blade_top),  # 剑尖
        (cx + blade_w // 2, blade_bottom),
        (cx + blade_w // 2 - int(10 * scale), blade_bottom + int(30 * scale)),
        (cx - blade_w // 2 + int(10 * scale), blade_bottom + int(30 * scale)),
        (cx - blade_w // 2, blade_bottom),
    ]
    draw.polygon(blade_points, fill=blade_color)

    # 剑刃中线高光
    highlight_w = int(12 * scale)
    draw.polygon([
        (cx - highlight_w // 2, blade_top + int(30 * scale)),
        (cx + highlight_w // 2, blade_top + int(30 * scale)),
        (cx + highlight_w // 2, blade_bottom - int(10 * scale)),
        (cx - highlight_w // 2, blade_bottom - int(10 * scale)),
    ], fill=(255, 255, 255, 120))

    # 剑柄
    hilt_w = int(90 * scale)
    hilt_h = int(50 * scale)
    hilt_y = blade_bottom + int(30 * scale)
    draw.rounded_rectangle(
        [cx - hilt_w // 2, hilt_y, cx + hilt_w // 2, hilt_y + hilt_h],
        radius=int(8 * scale),
        fill=hilt_color
    )

    # 握把
    grip_w = int(34 * scale)
    grip_h = int(90 * scale)
    grip_y = hilt_y + hilt_h
    draw.rounded_rectangle(
        [cx - grip_w // 2, grip_y, cx + grip_w // 2, grip_y + grip_h],
        radius=int(6 * scale),
        fill=grip_color
    )

    # 剑柄底部宝石
    gem_r = int(18 * scale)
    draw.ellipse(
        [cx - gem_r, grip_y + grip_h + int(4 * scale),
         cx + gem_r, grip_y + grip_h + int(4 * scale) + gem_r * 2],
        fill=gem_color
    )

    # 光晕
    if glow_color:
        glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
        glow_draw = ImageDraw.Draw(glow)
        glow_r = int(180 * scale)
        for r in range(glow_r, 0, -10):
            alpha = int(40 * (1 - r / glow_r))
            glow_draw.ellipse(
                [cx - r, cy - r, cx + r, cy + r],
                fill=glow_color + (alpha,)
            )
        return glow
    return None


def draw_element_orbs(draw, cx, cy, scale, colors):
    """在周围绘制代表五行的小圆点。"""
    positions = [
        (cx - int(200 * scale), cy - int(60 * scale)),  # 左
        (cx + int(200 * scale), cy - int(60 * scale)),  # 右
        (cx, cy - int(230 * scale)),  # 上
        (cx - int(110 * scale), cy + int(180 * scale)),  # 左下
        (cx + int(110 * scale), cy + int(180 * scale)),  # 右下
    ]
    for (x, y), color in zip(positions, colors):
        r = int(24 * scale)
        # 外圈光晕
        draw.ellipse([x - r - 8, y - r - 8, x + r + 8, y + r + 8], fill=(255, 255, 255, 60))
        draw.ellipse([x - r, y - r, x + r, y + r], fill=color)


def make_light_icon():
    """生成默认（亮色）图标。"""
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 渐变背景
    draw_gradient_bg(draw, SIZE, (34, 139, 34), (20, 80, 20))

    # 地面纹理：几片淡淡的草地斑块
    for _ in range(8):
        import random
        x = random.randint(100, SIZE - 100)
        y = random.randint(100, SIZE - 100)
        r = random.randint(60, 150)
        alpha = random.randint(15, 40)
        draw.ellipse([x - r, y - r, x + r, y + r], fill=(50, 160, 50, alpha))

    # 五行元素颜色：金、木、水、火、土
    element_colors = [
        (255, 215, 0),   # 金
        (50, 205, 50),   # 木
        (30, 144, 255),  # 水
        (255, 69, 0),    # 火
        (160, 82, 45),   # 土
    ]
    draw_element_orbs(draw, SIZE // 2, SIZE // 2 + 40, 1.0, element_colors)

    # 画剑并叠加光晕
    glow = draw_sword(
        draw, SIZE // 2, SIZE // 2 + 20, 1.0,
        blade_color=(220, 220, 230),
        hilt_color=(218, 165, 32),
        glow_color=(255, 255, 200)
    )
    if glow:
        img = Image.alpha_composite(img, glow)
        draw = ImageDraw.Draw(img)
        # 重新画剑（因为光晕盖住了）
        draw_sword(
            draw, SIZE // 2, SIZE // 2 + 20, 1.0,
            blade_color=(240, 240, 255),
            hilt_color=(238, 180, 34),
            glow_color=None
        )

    # 应用圆角
    mask = rounded_rect_mask(SIZE)
    result = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    result.paste(img, (0, 0), mask)
    return result


def make_dark_icon():
    """生成暗色模式图标。"""
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 深蓝紫色暗色背景
    draw_gradient_bg(draw, SIZE, (25, 25, 60), (10, 10, 30))

    # 暗色模式下的元素颜色更柔和
    element_colors = [
        (200, 180, 80),   # 金
        (60, 160, 60),    # 木
        (60, 130, 200),   # 水
        (180, 70, 40),    # 火
        (130, 80, 50),    # 土
    ]
    draw_element_orbs(draw, SIZE // 2, SIZE // 2 + 40, 1.0, element_colors)

    glow = draw_sword(
        draw, SIZE // 2, SIZE // 2 + 20, 1.0,
        blade_color=(200, 200, 210),
        hilt_color=(180, 150, 60),
        glow_color=(200, 200, 255)
    )
    if glow:
        img = Image.alpha_composite(img, glow)
        draw = ImageDraw.Draw(img)
        draw_sword(
            draw, SIZE // 2, SIZE // 2 + 20, 1.0,
            blade_color=(220, 220, 235),
            hilt_color=(200, 160, 70),
            glow_color=None
        )

    mask = rounded_rect_mask(SIZE)
    result = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    result.paste(img, (0, 0), mask)
    return result


def make_tinted_icon():
    """生成 tinted 模式图标：纯白图形，透明背景。"""
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    white = (255, 255, 255)

    # 简化版剑，纯白色
    draw_sword(
        draw, SIZE // 2, SIZE // 2 + 20, 1.0,
        blade_color=white,
        hilt_color=white,
        grip_color=white,
        gem_color=white,
        glow_color=None
    )

    # 元素小圆点也白色
    positions = [
        (SIZE // 2 - 200, SIZE // 2 - 20),
        (SIZE // 2 + 200, SIZE // 2 - 20),
        (SIZE // 2, SIZE // 2 - 190),
        (SIZE // 2 - 110, SIZE // 2 + 220),
        (SIZE // 2 + 110, SIZE // 2 + 220),
    ]
    for x, y in positions:
        r = 24
        draw.ellipse([x - r, y - r, x + r, y + r], fill=white)

    # tinted 图标不需要圆角，系统会处理
    return img


def save_icon(img, filename):
    """保存 PNG 图标。"""
    path = os.path.join(OUTPUT_DIR, filename)
    img.save(path, "PNG")
    print(f"Saved: {path}")


def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    light = make_light_icon()
    dark = make_dark_icon()
    tinted = make_tinted_icon()

    save_icon(light, "AppIcon~ios-marketing.png")
    save_icon(dark, "AppIcon~ios-marketing-dark.png")
    save_icon(tinted, "AppIcon~ios-marketing-tinted.png")

    contents = {
        "images": [
            {
                "filename": "AppIcon~ios-marketing.png",
                "idiom": "universal",
                "platform": "ios",
                "size": "1024x1024"
            },
            {
                "appearances": [
                    {"appearance": "luminosity", "value": "dark"}
                ],
                "filename": "AppIcon~ios-marketing-dark.png",
                "idiom": "universal",
                "platform": "ios",
                "size": "1024x1024"
            },
            {
                "appearances": [
                    {"appearance": "luminosity", "value": "tinted"}
                ],
                "filename": "AppIcon~ios-marketing-tinted.png",
                "idiom": "universal",
                "platform": "ios",
                "size": "1024x1024"
            }
        ],
        "info": {
            "author": "xcode",
            "version": 1
        }
    }

    with open(os.path.join(OUTPUT_DIR, "Contents.json"), "w") as f:
        json.dump(contents, f, indent=2)
    print("Updated Contents.json")


if __name__ == "__main__":
    main()
