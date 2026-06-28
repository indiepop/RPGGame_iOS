#!/bin/bash
# 创建 Xcode 项目结构

PROJECT_NAME="RPGGame"
BUNDLE_ID="com.yourname.rpggame"

# 创建项目目录
mkdir -p "$PROJECT_NAME"
cd "$PROJECT_NAME"

# 创建源文件目录结构
mkdir -p Sources/{App,Models,Scenes,Systems,UI,Utils}
mkdir -p Resources
mkdir -p Tests

echo "Project structure created!"
echo ""
echo "Next steps:"
echo "1. Open Xcode"
echo "2. File -> New -> Project -> iOS -> App"
echo "3. Name: RPGGame"
echo "4. Interface: SwiftUI"
echo "5. Save to: /Users/yangzhuo/RPGGame_iOS/"
echo "6. Replace the generated files with the code I provided"
