extends Node
class_name CombatManager

# --- Sinais para a Interface (Soberania de Comunicação) ---
signal combat_log(message: String)
signal combat_finished(winner_name: String)

# --- Máquina de Estados (Teoria dos Sistemas) ---
enum State { READY, PLAYER_TURN, ENEMY_TURN, RESOLUTION }
var current_state = State.READY

# --- Injeção de Dependência (O DNA dos Robôs) ---
@export var player_robot: RobotData
@export var enemy_robot: RobotData

# --- Ponto de Entrada (O Despertar do Kernel) ---
func _ready():
	print("--- SISTEMA DE COMBATE INICIALIZADO ---")
	print("Status do Hardware: Razer Blade Stealth [OK]")
	
	# Verificação de segurança para evitar Null Instance Errors
	if player_robot == null or enemy_robot == null:
		print("[AVISO]: Aguardando atribuição de RobotData no Inspector.")
	else:
		print("Robôs detectados: " + player_robot.robot_name + " vs " + enemy_robot.robot_name)
		# Se quiser testar o combate imediatamente no F6, descomente a linha abaixo:
		start_combat()

# --- Lógica de Orquestração (Estratégia Militar) ---
func start_combat():
	if current_state != State.READY: return
	
	current_state = State.PLAYER_TURN
	var msg = "A luta começou! " + player_robot.robot_name + " vs " + enemy_robot.robot_name
	print("[SISTEMA]: " + msg)
	emit_signal("combat_log", msg)

func execute_attack(attacker: RobotData, target: RobotData):
	# RNG: Variabilidade abiológica simulada
	var damage = attacker.attack_power + (randi() % 5) 
	target.health -= damage
	
	var msg = attacker.robot_name + " executou ataque! Dano: " + str(damage)
	print("[COMBATE]: " + msg)
	emit_signal("combat_log", msg)
	
	if target.health <= 0:
		current_state = State.RESOLUTION
		print("[SISTEMA]: " + attacker.robot_name + " venceu a batalha.")
		emit_signal("combat_finished", attacker.robot_name)
	else:
		# Troca de Contexto (Context Switching)
		current_state = State.ENEMY_TURN if current_state == State.PLAYER_TURN else State.PLAYER_TURN
