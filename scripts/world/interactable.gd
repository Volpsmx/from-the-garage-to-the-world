class_name WorldInteractable
extends Node2D

@export var interaction_id: String = "garage_workbench"
@export var title: String = "Workbench"
@export_multiline var description: String = "Use this place to work on your music."
@export var interaction_radius: float = 48.0

func can_interact(actor_position: Vector2) -> bool:
	return global_position.distance_to(actor_position) <= interaction_radius
