#!/usr/bin/env ruby
require 'xcodeproj'

project_path = '/Users/yangzhuo/RPGGame_iOS/RPGGame/RPGGame.xcodeproj'
project = Xcodeproj::Project.open(project_path)

main_target = project.targets.find { |t| t.name == 'RPGGame' }
raise 'RPGGame target not found' unless main_target

# 如果测试目标已存在则跳过
if project.targets.any? { |t| t.name == 'RPGGameTests' }
  puts 'RPGGameTests target already exists'
  exit 0
end

# 创建测试目标
test_target = project.new_target(
  'com.apple.product-type.bundle.unit-test',
  'RPGGameTests',
  :ios,
  '26.5',
  nil,
  nil
)

test_target.build_configurations.each do |config|
  config.build_settings['BUNDLE_LOADER'] = '$(TEST_HOST)'
  config.build_settings['TEST_HOST'] = '$(BUILT_PRODUCTS_DIR)/RPGGame.app/RPGGame'
  config.build_settings['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@loader_path/Frameworks']
  config.build_settings['TARGETED_DEVICE_FAMILY'] = '1,2'
  config.build_settings['SWIFT_VERSION'] = '5.0'
  config.build_settings['GENERATE_INFOPLIST_FILE'] = 'YES'
end

# 添加主目标依赖
test_target.add_dependency(main_target)

# 添加测试文件引用
tests_group = project.main_group.find_subpath('RPGGameTests', true)
tests_group.set_source_tree('SOURCE_ROOT')
tests_group.set_path('RPGGameTests')

Dir.glob('/Users/yangzhuo/RPGGame_iOS/RPGGame/RPGGameTests/*.swift').each do |file|
  ref = tests_group.new_reference(file)
  test_target.add_file_references([ref])
end

project.save
puts 'RPGGameTests target added successfully'
