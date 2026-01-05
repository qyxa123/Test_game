# Echoes of the Void 测试指南

## 测试计划概述

本项目包含完整的测试计划，涵盖单元测试、集成测试、系统测试和验收测试。测试文件组织如下：

- `test_plan.md` - 详细的测试计划文档
- `test_runner.gd` - 测试运行器，用于统一管理和运行所有测试
- `test_game_manager.gd` - GameManager组件的单元测试
- `test_player.gd` - Player组件的单元测试
- `test_collectible.gd` - Collectible组件的单元测试
- `test_door.gd` - Door组件的单元测试
- `test_level_manager.gd` - LevelManager组件的单元测试
- `integration_test_scene.tscn` - 集成测试场景

## 运行测试

### 运行所有测试

1. 在Godot编辑器中打开项目
2. 运行测试场景 `res://test/integration_test_scene.tscn`
3. 查看输出面板中的测试结果

### 运行特定测试

1. 修改 `test_runner.gd` 中的 `run_mode` 变量以选择要运行的测试类型
2. 或者，直接运行特定的测试脚本

### 运行模式选项

- `RunMode.ALL_TESTS` - 运行所有单元测试和集成测试
- `RunMode.UNIT_TESTS` - 仅运行单元测试
- `RunMode.INTEGRATION_TESTS` - 仅运行集成测试
- `RunMode.GAME_MANAGER_TEST` - 仅运行GameManager测试
- `RunMode.PLAYER_TEST` - 仅运行Player测试
- `RunMode.COLLECTIBLE_TEST` - 仅运行Collectible测试
- `RunMode.DOOR_TEST` - 仅运行Door测试
- `RunMode.LEVEL_MANAGER_TEST` - 仅运行LevelManager测试

## 测试结果解读

测试完成后，会在输出面板中显示详细的测试结果摘要，包括：

- 总测试数量
- 通过的测试数量
- 失败的测试数量
- 成功率百分比
- 失败测试的详细错误信息

## 添加新测试

要添加新的测试，请按照以下步骤操作：

1. 在 `test/` 目录下创建新的测试脚本文件
2. 按照现有测试的结构编写测试代码
3. 在 `test_runner.gd` 中添加新测试的引用
4. 运行测试验证新添加的测试是否正常工作

## 测试最佳实践

1. **测试隔离**：每个测试应该独立运行，不依赖于其他测试的状态
2. **模拟对象**：使用模拟对象（Mock）来隔离被测试的组件
3. **断言验证**：使用断言来验证测试结果是否符合预期
4. **边界条件**：测试正常情况和边界条件
5. **测试覆盖**：确保测试覆盖所有重要的功能和代码路径

## 故障排除

如果测试失败，请检查以下几点：

1. 查看错误信息以确定问题所在
2. 检查被测试组件的代码是否有更改
3. 确保测试环境设置正确
4. 检查模拟对象是否正确设置

## 持续集成

建议将测试集成到持续集成流程中，以便在每次代码更改后自动运行测试，确保代码质量。

## 联系方式

如有测试相关的问题或建议，请联系项目团队。