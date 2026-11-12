#!/bin/bash
#
# 通用 Ad Hoc 打包脚本（上传蒲公英用）
#
# 用法（三选一）：
#   1) 只改下面 MODULE_NAME 一行，然后双击运行
#   2) 终端传模块名：  ./打Adhoc包.command MKBeaconXPlus
#   3) 终端传完整路径：./打Adhoc包.command /Users/aa/Desktop/MKBXPApp/Modules/MKBeaconXDButton
#
# 产物：直接输出到该模块的根目录，文件名为 <工程名>_<版本>_adhoc_<build>.ipa
#       打包完成后自动在 Finder 中选中该文件
#

set -o pipefail

# ================= 每次只改这一行 =================
MODULE_NAME="MKBXPSeriesSlathf"
# =================================================

MODULES_ROOT="/Users/aa/Desktop/MKBXPApp/Modules"   # 全部模块所在的父目录
TEAM_ID=""                                          # 留空则自动从工程里读取

die() {
    echo ""
    echo "❌ $1"
    echo ""
    echo "按回车键关闭窗口..."
    read -r
    exit 1
}

# ---------- 解析模块路径 ----------
INPUT="$1"
if [ -z "$INPUT" ]; then
    INPUT="$MODULE_NAME"
fi

case "$INPUT" in
    /*) MODULE_DIR="$INPUT" ;;
    *)  MODULE_DIR="$MODULES_ROOT/$INPUT" ;;
esac
MODULE_DIR="${MODULE_DIR%/}"

echo "=============================================="
echo " 通用 Ad Hoc 打包脚本"
echo " 模块目录 : $MODULE_DIR"
echo "=============================================="
echo ""

[ -d "$MODULE_DIR" ] || die "模块目录不存在: $MODULE_DIR"

PROJECT=$(/bin/ls -d "$MODULE_DIR"/Example/*.xcodeproj 2>/dev/null | /usr/bin/head -1)
[ -n "$PROJECT" ] || die "在 $MODULE_DIR/Example 下没找到 .xcodeproj"

PROJECT_NAME=$(/usr/bin/basename "$PROJECT" .xcodeproj)

# ---------- Scheme：优先找 -Example ----------
SCHEME=$(/usr/bin/xcodebuild -list -project "$PROJECT" 2>/dev/null \
    | /usr/bin/sed -n '/Schemes:/,$p' \
    | /usr/bin/grep -E "Example" | /usr/bin/head -1 | /usr/bin/xargs)
if [ -z "$SCHEME" ]; then
    SCHEME=$(/usr/bin/xcodebuild -list -project "$PROJECT" 2>/dev/null \
        | /usr/bin/sed -n '/Schemes:/,$p' \
        | /usr/bin/grep -v "Schemes:" | /usr/bin/head -1 | /usr/bin/xargs)
fi
[ -n "$SCHEME" ] || die "找不到可用的 Scheme，请手动打开工程检查"

# ---------- adhoc 配置是否存在 ----------
# 兼容两种 project.pbxproj 格式：
#   old-style ASCII ：name = adhoc;
#   XML plist       ：<string>adhoc</string>
CONFIG="adhoc"
if ! /usr/bin/grep -qE "(name = adhoc;|<string>adhoc</string>)" "$PROJECT/project.pbxproj" 2>/dev/null; then
    CONFIG="Release"
fi

# ---------- Team ID ----------
if [ -z "$TEAM_ID" ]; then
    # XML plist 格式：<key>DEVELOPMENT_TEAM</key> 的下一行是 <string>XXXXXXXXXX</string>
    TEAM_ID=$(/usr/bin/sed -n '/<key>DEVELOPMENT_TEAM<\/key>/{n;s/.*<string>\([A-Za-z0-9]*\)<\/string>.*/\1/p;}' "$PROJECT/project.pbxproj" 2>/dev/null | /usr/bin/head -1)
fi
if [ -z "$TEAM_ID" ]; then
    # old-style ASCII plist 格式：DEVELOPMENT_TEAM = XXXXXXXXXX;
    TEAM_ID=$(/usr/bin/grep -oE "DEVELOPMENT_TEAM = [A-Za-z0-9]+;" "$PROJECT/project.pbxproj" 2>/dev/null \
        | /usr/bin/head -1 | /usr/bin/sed -E 's/.*= ([A-Za-z0-9]+);/\1/')
fi
[ -n "$TEAM_ID" ] || die "工程里没有 DEVELOPMENT_TEAM，请在脚本里手动填 TEAM_ID"

OUT_DIR="$MODULE_DIR"
WORK="$HOME/Library/Caches/AdhocExport/${PROJECT_NAME}"
ARCHIVE="$WORK/${PROJECT_NAME}.xcarchive"
DD="$WORK/DerivedData"
EXPORT_DIR="$WORK/export"

echo "工程     : $(/usr/bin/basename "$PROJECT")"
echo "Scheme   : $SCHEME"
echo "配置     : $CONFIG"
echo "Team ID  : $TEAM_ID"
echo "输出目录 : $OUT_DIR"
echo ""

/bin/rm -rf "$ARCHIVE" "$EXPORT_DIR"
/bin/mkdir -p "$WORK" "$OUT_DIR"

# ---------- 0. 解析 SPM 依赖（工程含 Package.swift / XCLocalSwiftPackageReference 时需要） ----------
if /usr/bin/grep -qE "(XCLocalSwiftPackageReference|XCRemoteSwiftPackageReference|packageProductDependencies)" "$PROJECT/project.pbxproj" 2>/dev/null; then
    echo "▶ 解析 SPM 依赖（首次较慢）..."
    /usr/bin/xcodebuild -resolvePackageDependencies \
        -project "$PROJECT" \
        -scheme "$SCHEME" \
        -derivedDataPath "$DD" \
        2>&1 | /usr/bin/grep -E "error:|resolved|Resolving" || true
    echo ""
fi

# ---------- 1. Archive ----------
echo "▶ Archive 中（首次较慢，之后有 DerivedData 缓存会快很多）..."
/usr/bin/xcodebuild archive \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -configuration "$CONFIG" \
    -destination 'generic/platform=iOS' \
    -archivePath "$ARCHIVE" \
    -derivedDataPath "$DD" \
    -allowProvisioningUpdates \
    DEVELOPMENT_TEAM="$TEAM_ID" \
    2>&1 | /usr/bin/grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)"

[ -d "$ARCHIVE" ] || die "Archive 失败，请检查上面的 error 信息"

# ---------- 2. 导出 IPA ----------
OPT_PLIST="$WORK/exportOptions.plist"

write_opt_plist() {
    /bin/cat > "$OPT_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>$1</string>
	<key>teamID</key>
	<string>${TEAM_ID}</string>
	<key>signingStyle</key>
	<string>automatic</string>
	<key>compileBitcode</key>
	<false/>
	<key>thinning</key>
	<string>&lt;none&gt;</string>
	<key>stripSwiftSymbols</key>
	<true/>
</dict>
</plist>
PLIST
}

export_ipa() {
    /bin/rm -rf "$EXPORT_DIR"
    write_opt_plist "$1"
    /usr/bin/xcodebuild -exportArchive \
        -archivePath "$ARCHIVE" \
        -exportPath "$EXPORT_DIR" \
        -exportOptionsPlist "$OPT_PLIST" \
        -allowProvisioningUpdates \
        2>&1 | /usr/bin/grep -E "error:|EXPORT (SUCCEEDED|FAILED)" >&2
    /bin/ls "$EXPORT_DIR"/*.ipa 2>/dev/null | /usr/bin/head -1
}

METHOD_LABEL="adhoc"
echo ""
echo "▶ 导出 IPA（ad-hoc）..."
RAW_IPA=$(export_ipa "ad-hoc")

# 该工程可能没有 ad-hoc 描述文件（bundle id 与现有 profile 不匹配时），降级为开发签名导出
if [ -z "$RAW_IPA" ]; then
    METHOD_LABEL="dev"
    echo ""
    echo "⚠️  ad-hoc 导出失败（工程无匹配的 Ad Hoc 描述文件），改用开发签名导出..."
    RAW_IPA=$(export_ipa "development")
fi

# 仍失败则直接复用 Archive 里已签名的 .app 组装 IPA，保证一定能出包
if [ -z "$RAW_IPA" ]; then
    METHOD_LABEL="dev"
    echo ""
    echo "⚠️  签名导出失败，直接使用 Archive 中已签名的 .app 组装 IPA..."
    APP_PATH=$(/bin/ls -d "$ARCHIVE"/Products/Applications/*.app 2>/dev/null | /usr/bin/head -1)
    [ -n "$APP_PATH" ] || die "Archive 里找不到 .app"
    PAYLOAD_DIR="$WORK/Payload"
    /bin/rm -rf "$PAYLOAD_DIR" "$WORK/manual.ipa"
    /bin/mkdir -p "$PAYLOAD_DIR"
    /bin/cp -R "$APP_PATH" "$PAYLOAD_DIR/"
    ( cd "$WORK" && /usr/bin/zip -qry "$WORK/manual.ipa" "Payload" )
    RAW_IPA="$WORK/manual.ipa"
fi

[ -n "$RAW_IPA" ] || die "导出 IPA 失败，请检查上面的 error 信息"

# ---------- 3. 重命名并放到模块根目录 ----------
APP_PLIST=$(/bin/ls -d "$ARCHIVE"/Products/Applications/*.app 2>/dev/null | /usr/bin/head -1)/Info.plist
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PLIST" 2>/dev/null)
BUILD=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$APP_PLIST" 2>/dev/null)
[ -n "$VERSION" ] || VERSION="unknown"
[ -n "$BUILD" ] || BUILD="unknown"

FINAL_IPA="$OUT_DIR/${PROJECT_NAME}_${VERSION}_${METHOD_LABEL}_${BUILD}.ipa"
/bin/rm -f "$FINAL_IPA"
/bin/cp "$RAW_IPA" "$FINAL_IPA"

echo ""
echo "✅ 打包完成"
echo "   版本: $VERSION ($BUILD)"
echo "   路径: $FINAL_IPA"
echo "   大小: $(/bin/ls -lh "$FINAL_IPA" | /usr/bin/awk '{print $5}')"
echo ""
echo "已打开 Finder 并选中该文件，直接拖到蒲公英即可。"

/usr/bin/open -R "$FINAL_IPA"
