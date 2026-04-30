extends Sprite2D

# 这个变量用来像秒表一样记录游戏运行了多久
var time_passed = 0.0 

func _process(delta):
	# delta 是每一帧经过的微小时间，把它累加起来
	time_passed += delta 
	
	# 核心魔法：使用 sin() 制造平滑的波浪效果
	# time_passed * 2.5 控制呼吸的【速度】(数字越大呼吸越快)
	# 0.04 控制呼吸的【幅度】(数字越大膨胀得越夸张)
	var breathe_effect = sin(time_passed * 2.5) * 0.04
	
	# 向日葵原本的基础大小是 1.0，加上波浪起伏的变化
	var current_size = 1.0 + breathe_effect
	
	# 将计算好的大小赋值给向日葵的 scale (缩放) 属性
	# Vector2 代表 X轴(宽)和 Y轴(高) 同时缩放
	scale = Vector2(current_size, current_size)
