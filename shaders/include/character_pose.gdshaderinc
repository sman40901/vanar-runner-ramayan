// Moves a sculpted figure in the vertex shader, so hundreds of them can run in one draw call.
// UV = leg, arm (the sign is the side). UV2 = tail (+) or wing (-), surface (1 fur, 0 skin, -0.5 cloth, -1 metal).
// pose = running phase, how hard it runs, how much it cheers, fur tint.

const float HIP = 0.95;
const float KNEE = 0.52;
const float SHOULDER = 1.485;

void pose_figure(inout vec3 p, inout vec3 n, vec2 limbs, float tail, vec4 pose) {
	float leg = abs(limbs.x), arm = abs(limbs.y), run = pose.y;
	float leg_phase = pose.x + (limbs.x < 0.0 ? PI : 0.0);
	float arm_phase = pose.x + (limbs.y > 0.0 ? PI : 0.0);

	float knee = -max(0.0, sin(leg_phase - 1.3)) * 1.35 * run * leg * smoothstep(0.57, 0.47, p.y);
	p.yz = turn(p.yz - vec2(KNEE, 0.0), knee) + vec2(KNEE, 0.0);
	n.yz = turn(n.yz, knee);

	float hip = (sin(leg_phase) * 0.8 + 0.14) * run * leg;
	p.yz = turn(p.yz - vec2(HIP, 0.0), hip) + vec2(HIP, 0.0);
	n.yz = turn(n.yz, hip);

	float shoulder = (sin(arm_phase) * 0.7 * run + pose.z * (2.2 + 0.3 * sin(pose.x + limbs.y))) * arm;
	p.yz = turn(p.yz - vec2(SHOULDER, 0.0), shoulder) + vec2(SHOULDER, 0.0);
	n.yz = turn(n.yz, shoulder);

	p.x += sin(pose.x * 0.5 + p.y * 3.5) * 0.12 * max(tail, 0.0);
	p.y += sin(pose.x) * 0.7 * abs(p.x) * max(-tail, 0.0);
}
