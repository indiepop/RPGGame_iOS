#!/bin/bash
# 修复 Xcode 项目文件路径引用

# 删除旧的项目文件
rm -rf RPGGame.xcodeproj

# 创建新的项目文件结构
mkdir -p RPGGame.xcodeproj

cat > RPGGame.xcodeproj/project.pbxproj << 'PBXEOF'
// !$*UTF8*$!
{
	archiveVersion = 1;
	classes = {
	};
	objectVersion = 55;
	objects = {

/* Begin PBXBuildFile section */
		AA000001 /* RPGGameApp.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000101 /* RPGGameApp.swift */; };
		AA000002 /* GameState.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000102 /* GameState.swift */; };
		AA000003 /* Constants.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000103 /* Constants.swift */; };
		AA000004 /* GameModels.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000104 /* GameModels.swift */; };
		AA000005 /* GameScene.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000105 /* GameScene.swift */; };
		AA000006 /* MonsterNode.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000106 /* MonsterNode.swift */; };
		AA000007 /* HUDView.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000107 /* HUDView.swift */; };
		AA000008 /* InventoryView.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000108 /* InventoryView.swift */; };
		AA000009 /* StatusView.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA000109 /* StatusView.swift */; };
		AA00000A /* ShopView.swift in Sources */ = {isa = PBXBuildFile; fileRef = AA00010A /* ShopView.swift */; };
/* End PBXBuildFile section */

/* Begin PBXFileReference section */
		AA000100 /* RPGGame.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = RPGGame.app; sourceTree = BUILT_PRODUCTS_DIR; };
		AA000101 /* RPGGameApp.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = RPGGameApp.swift; path = RPGGame/Sources/App/RPGGameApp.swift; sourceTree = SOURCE_ROOT; };
		AA000102 /* GameState.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = GameState.swift; path = RPGGame/Sources/Utils/GameState.swift; sourceTree = SOURCE_ROOT; };
		AA000103 /* Constants.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = Constants.swift; path = RPGGame/Sources/Utils/Constants.swift; sourceTree = SOURCE_ROOT; };
		AA000104 /* GameModels.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = GameModels.swift; path = RPGGame/Sources/Models/GameModels.swift; sourceTree = SOURCE_ROOT; };
		AA000105 /* GameScene.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = GameScene.swift; path = RPGGame/Sources/Scenes/GameScene.swift; sourceTree = SOURCE_ROOT; };
		AA000106 /* MonsterNode.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = MonsterNode.swift; path = RPGGame/Sources/Systems/MonsterNode.swift; sourceTree = SOURCE_ROOT; };
		AA000107 /* HUDView.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = HUDView.swift; path = RPGGame/Sources/UI/HUDView.swift; sourceTree = SOURCE_ROOT; };
		AA000108 /* InventoryView.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = InventoryView.swift; path = RPGGame/Sources/UI/InventoryView.swift; sourceTree = SOURCE_ROOT; };
		AA000109 /* StatusView.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = StatusView.swift; path = RPGGame/Sources/UI/StatusView.swift; sourceTree = SOURCE_ROOT; };
		AA00010A /* ShopView.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = ShopView.swift; path = RPGGame/Sources/UI/ShopView.swift; sourceTree = SOURCE_ROOT; };
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
		AA000200 /* Frameworks */ = {
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
		AA000300 = {
			isa = PBXGroup;
			children = (
				AA000301 /* RPGGame */,
				AA000302 /* Products */,
			);
			sourceTree = "<group>";
		};
		AA000301 /* RPGGame */ = {
			isa = PBXGroup;
			children = (
				AA000401 /* App */,
				AA000402 /* Models */,
				AA000403 /* Scenes */,
				AA000404 /* Systems */,
				AA000405 /* UI */,
				AA000406 /* Utils */,
			);
			path = RPGGame;
			sourceTree = "<group>";
		};
		AA000302 /* Products */ = {
			isa = PBXGroup;
			children = (
				AA000100 /* RPGGame.app */,
			);
			name = Products;
			sourceTree = "<group>";
		};
		AA000401 /* App */ = {
			isa = PBXGroup;
			children = (
				AA000101 /* RPGGameApp.swift */,
			);
			name = App;
			sourceTree = "<group>";
		};
		AA000402 /* Models */ = {
			isa = PBXGroup;
			children = (
				AA000104 /* GameModels.swift */,
			);
			name = Models;
			sourceTree = "<group>";
		};
		AA000403 /* Scenes */ = {
			isa = PBXGroup;
			children = (
				AA000105 /* GameScene.swift */,
			);
			name = Scenes;
			sourceTree = "<group>";
		};
		AA000404 /* Systems */ = {
			isa = PBXGroup;
			children = (
				AA000106 /* MonsterNode.swift */,
			);
			name = Systems;
			sourceTree = "<group>";
		};
		AA000405 /* UI */ = {
			isa = PBXGroup;
			children = (
				AA000107 /* HUDView.swift */,
				AA000108 /* InventoryView.swift */,
				AA000109 /* StatusView.swift */,
				AA00010A /* ShopView.swift */,
			);
			name = UI;
			sourceTree = "<group>";
		};
		AA000406 /* Utils */ = {
			isa = PBXGroup;
			children = (
				AA000102 /* GameState.swift */,
				AA000103 /* Constants.swift */,
			);
			name = Utils;
			sourceTree = "<group>";
		};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
		AA000500 /* RPGGame */ = {
			isa = PBXNativeTarget;
			buildConfigurationList = AA000501 /* Build configuration list for PBXNativeTarget "RPGGame" */;
			buildPhases = (
				AA000502 /* Sources */,
				AA000200 /* Frameworks */,
				AA000503 /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = RPGGame;
			productName = RPGGame;
			productReference = AA000100 /* RPGGame.app */;
			productType = "com.apple.product-type.application";
		};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
		AA000600 /* Project object */ = {
			isa = PBXProject;
			buildConfigurationList = AA000601 /* Build configuration list for PBXProject "RPGGame" */;
			compatibilityVersion = "Xcode 13.0";
			developmentRegion = en;
			hasScannedForEncodings = 0;
			knownRegions = (
				en,
				Base,
			);
			mainGroup = AA000300;
			productRefGroup = AA000302 /* Products */;
			projectDirPath = "";
			projectRoot = "";
			targets = (
				AA000500 /* RPGGame */,
			);
		};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
		AA000503 /* Resources */ = {
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
		AA000502 /* Sources */ = {
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				AA000001 /* RPGGameApp.swift in Sources */,
				AA000002 /* GameState.swift in Sources */,
				AA000003 /* Constants.swift in Sources */,
				AA000004 /* GameModels.swift in Sources */,
				AA000005 /* GameScene.swift in Sources */,
				AA000006 /* MonsterNode.swift in Sources */,
				AA000007 /* HUDView.swift in Sources */,
				AA000008 /* InventoryView.swift in Sources */,
				AA000009 /* StatusView.swift in Sources */,
				AA00000A /* ShopView.swift in Sources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXSourcesBuildPhase section */

/* Begin XCBuildConfiguration section */
		AA000700 /* Debug */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				DEVELOPMENT_TEAM = "";
				GENERATE_INFOPLIST_FILE = YES;
				INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;
				INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;
				INFOPLIST_KEY_UILaunchScreen_Generation = YES;
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = "UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight";
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone = "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight";
				IPHONEOS_DEPLOYMENT_TARGET = 15.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.yourname.RPGGame;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = "1,2";
			};
			name = Debug;
		};
		AA000701 /* Release */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				DEVELOPMENT_TEAM = "";
				GENERATE_INFOPLIST_FILE = YES;
				INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;
				INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;
				INFOPLIST_KEY_UILaunchScreen_Generation = YES;
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight";
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone = "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight";
				IPHONEOS_DEPLOYMENT_TARGET = 15.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.yourname.RPGGame;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = "1,2";
			};
			name = Release;
		};
		AA000702 /* Debug */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ANALYZER_NONNULL = YES;
				CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
				CLANG_CXX_LANGUAGE_STANDARD = "gnu++17";
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				CLANG_ENABLE_OBJC_WEAK = YES;
				CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING = YES;
				CLANG_WARN_BOOL_CONVERSION = YES;
				CLANG_WARN_COMMA = YES;
				CLANG_WARN_CONSTANT_CONVERSION = YES;
				CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
				CLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;
				CLANG_WARN_DOCUMENTATION_COMMENTS = YES;
				CLANG_WARN_EMPTY_BODY = YES;
				CLANG_WARN_ENUM_CONVERSION = YES;
				CLANG_WARN_INFINITE_RECURSION = YES;
				CLANG_WARN_INT_CONVERSION = YES;
				CLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;
				CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;
				CLANG_WARN_OBJC_LITERAL_CONVERSION = YES;
				CLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
				CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;
				CLANG_WARN_RANGE_LOOP_ANALYSIS = YES;
				CLANG_WARN_STRICT_PROTOTYPES = YES;
				CLANG_WARN_SUSPICIOUS_MOVE = YES;
				CLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
				CLANG_WARN_UNREACHABLE_CODE = YES;
				CLANG_WARN__DUPLICATE_METHOD_MATCH = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = dwarf;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				ENABLE_TESTABILITY = YES;
				GCC_C_LANGUAGE_STANDARD = gnu11;
				GCC_DYNAMIC_NO_PIC = NO;
				GCC_NO_COMMON_BLOCKS = YES;
				GCC_OPTIMIZATION_LEVEL = 0;
				GCC_PREPROCESSOR_DEFINITIONS = (
					"DEBUG=1",
					"$(inherited)",
				);
				GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
				GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
				GCC_WARN_UNDECLARED_SELECTOR = YES;
				GCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
				GCC_WARN_UNUSED_FUNCTION = YES;
				GCC_WARN_UNUSED_VARIABLE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 15.0;
				MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
				MTL_FAST_MATH = YES;
				ONLY_ACTIVE_ARCH = YES;
				SDKROOT = iphoneos;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
			};
			name = Debug;
		};
		AA000703 /* Release */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ANALYZER_NONNULL = YES;
				CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
				CLANG_CXX_LANGUAGE_STANDARD = "gnu++17";
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				CLANG_ENABLE_OBJC_WEAK = YES;
				CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING = YES;
				CLANG_WARN_BOOL_CONVERSION = YES;
				CLANG_WARN_COMMA = YES;
				CLANG_WARN_CONSTANT_CONVERSION = YES;
				CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
				CLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;
				CLANG_WARN_DOCUMENTATION_COMMENTS = YES;
				CLANG_WARN_EMPTY_BODY = YES;
				CLANG_WARN_ENUM_CONVERSION = YES;
				CLANG_WARN_INFINITE_RECURSION = YES;
				CLANG_WARN_INT_CONVERSION = YES;
				CLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;
				CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;
				CLANG_WARN_OBJC_LITERAL_CONVERSION = YES;
				CLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
				CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;
				CLANG_WARN_RANGE_LOOP_ANALYSIS = YES;
				CLANG_WARN_STRICT_PROTOTYPES = YES;
				CLANG_WARN_SUSPICIOUS_MOVE = YES;
				CLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
				CLANG_WARN_UNREACHABLE_CODE = YES;
				CLANG_WARN__DUPLICATE_METHOD_MATCH = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				ENABLE_NS_ASSERTIONS = NO;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				GCC_C_LANGUAGE_STANDARD = gnu11;
				GCC_NO_COMMON_BLOCKS = YES;
				GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
				GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
				GCC_WARN_UNDECLARED_SELECTOR = YES;
				GCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
				GCC_WARN_UNUSED_FUNCTION = YES;
				GCC_WARN_UNUSED_VARIABLE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 15.0;
				MTL_ENABLE_DEBUG_INFO = NO;
				MTL_FAST_MATH = YES;
				SDKROOT = iphoneos;
				SWIFT_COMPILATION_MODE = wholemodule;
				SWIFT_OPTIMIZATION_LEVEL = "-O";
				VALIDATE_PRODUCT = YES;
			};
			name = Release;
		};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
		AA000501 /* Build configuration list for PBXNativeTarget "RPGGame" */ = {
			isa = XCConfigurationList;
			buildConfigurations = (
				AA000700 /* Debug */,
				AA000701 /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
		AA000601 /* Build configuration list for PBXProject "RPGGame" */ = {
			isa = XCConfigurationList;
			buildConfigurations = (
				AA000702 /* Debug */,
				AA000703 /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
/* End XCConfigurationList section */
	};
	rootObject = AA000600 /* Project object */;
}
PBXEOF

echo "Project file fixed!"
