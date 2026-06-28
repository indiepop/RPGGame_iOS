#!/usr/bin/env ruby
require 'xcodeproj'

project_path = '/Users/yangzhuo/RPGGame_iOS/RPGGame/RPGGame.xcodeproj'
project = Xcodeproj::Project.open(project_path)

main_target = project.targets.find { |t| t.name == 'RPGGame' }
test_target = project.targets.find { |t| t.name == 'RPGGameTests' }
raise 'Targets not found' unless main_target && test_target

scheme_path = File.join(project_path, 'xcshareddata', 'xcschemes', 'RPGGame.xcscheme')
FileUtils.mkdir_p(File.dirname(scheme_path))

scheme = Xcodeproj::XCScheme.new
build_action = Xcodeproj::XCScheme::BuildAction.new
build_action_entry_app = Xcodeproj::XCScheme::BuildAction::Entry.new(main_target)
build_action_entry_app.build_for_testing = true
build_action_entry_app.build_for_running = true
build_action_entry_test = Xcodeproj::XCScheme::BuildAction::Entry.new(test_target)
build_action_entry_test.build_for_testing = true
build_action_entry_test.build_for_running = false
build_action.add_entry(build_action_entry_app)
build_action.add_entry(build_action_entry_test)
scheme.build_action = build_action

test_action = Xcodeproj::XCScheme::TestAction.new
test_action.add_testable(Xcodeproj::XCScheme::TestAction::TestableReference.new(test_target))
scheme.test_action = test_action

launch_action = Xcodeproj::XCScheme::LaunchAction.new(main_target)
scheme.launch_action = launch_action

profile_action = Xcodeproj::XCScheme::ProfileAction.new(main_target)
scheme.profile_action = profile_action

analyze_action = Xcodeproj::XCScheme::AnalyzeAction.new(main_target)
scheme.analyze_action = analyze_action

archive_action = Xcodeproj::XCScheme::ArchiveAction.new(main_target)
scheme.archive_action = archive_action

scheme.save_as(project_path, 'RPGGame', true)
puts 'Scheme updated with test action'
