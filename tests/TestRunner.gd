extends Node

# 测试运行器 - 用于自动化测试

# 测试套件
var test_suites: Dictionary = {}

# 测试结果
var test_results: Dictionary = {
    "total_tests": 0,
    "passed_tests": 0,
    "failed_tests": 0,
    "failures": []
}

# 信号
signal test_completed(results)

func _ready():
    # 自动发现并注册测试套件
    _discover_test_suites()
    
    # 运行所有测试
    run_all_tests()

func _discover_test_suites():
    # 在这里可以添加自动发现测试套件的逻辑
    # 例如，扫描特定目录下的测试脚本
    # 为了简单起见，我们手动注册
    # register_suite("PlayerTests", PlayerTests.new())
    # register_suite("LevelManagerTests", LevelManagerTests.new())
    # register_suite("SoundManagerTests", SoundManagerTests.new())
    pass

func register_suite(suite_name: String, suite_instance: Node):
    # 注册测试套件
    test_suites[suite_name] = suite_instance
    add_child(suite_instance)

func run_all_tests():
    # 运行所有测试套件
    print("开始运行所有测试...")
    
    # for suite_name in test_suites:
    #     run_test_suite(suite_name)
    
    # # 打印测试结果
    # _print_test_results()
    
    # # 发送测试完成信号
    # emit_signal("test_completed", test_results)
    
    # # 退出测试
    # get_tree().quit()

func run_test_suite(suite_name: String):
    # 运行指定的测试套件
    if not test_suites.has(suite_name):
        print("错误：找不到测试套件: " + suite_name)
        return
    
    var suite = test_suites[suite_name]
    var methods = suite.get_method_list()
    
    for method in methods:
        if method.name.begins_with("test_"):
            await _run_test(suite, method.name)

func _run_test(suite: Node, test_name: String):
    # 运行单个测试
    test_results.total_tests += 1
    print("  运行测试: " + test_name)
    
    var result = await suite.call(test_name)
    
    if result is bool and result:
        test_results.passed_tests += 1
    else:
        test_results.failed_tests += 1
        var failure_info = {
            "suite": suite.name,
            "test": test_name,
            "message": result if result is String else "测试失败"
        }
        test_results.failures.append(failure_info)
        print("    [失败] " + failure_info.message)

func _print_test_results():
    # 打印测试结果
    print("\n--- 测试结果 ---")
    print("总测试数: %d" % test_results.total_tests)
    print("通过: %d" % test_results.passed_tests)
    print("失败: %d" % test_results.failed_tests)
    
    if test_results.failed_tests > 0:
        print("\n失败详情:")
        for failure in test_results.failures:
            print("  - [%s] %s: %s" % [failure.suite, failure.test, failure.message])
    print("-----------------")

# --- 断言方法 ---

func assert_true(condition: bool, message: String = "断言失败：条件不为真") -> bool:
    if not condition:
        return message
    return true

func assert_false(condition: bool, message: String = "断言失败：条件不为假") -> bool:
    if condition:
        return message
    return true

func assert_equal(a, b, message: String = "断言失败：值不相等") -> bool:
    if a != b:
        return message + " (预期: %s, 实际: %s)" % [str(b), str(a)]
    return true

func assert_not_equal(a, b, message: String = "断言失败：值相等") -> bool:
    if a == b:
        return message + " (值: %s)" % [str(a)]
    return true

func assert_is_null(value, message: String = "断言失败：值不为null") -> bool:
    if value != null:
        return message
    return true

func assert_is_not_null(value, message: String = "断言失败：值为null") -> bool:
    if value == null:
        return message
    return true

func assert_has_method(object: Object, method: String, message: String = "断言失败：对象没有该方法") -> bool:
    if not object.has_method(method):
        return message + " (方法: %s)" % [method]
    return true
