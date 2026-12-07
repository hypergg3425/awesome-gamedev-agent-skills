class_name LineMesh
extends RefCounted
## Builds one ArrayMesh from many polylines. Every polyline point becomes two vertices at the SAME position whose UV is the
## (mitred) normal and whose colour.r is the side (-1 / +1); the line.gdshader vertex stage pushes them apart by half the line
## width, so the width follows the zoom through a uniform and the mesh is built once. One mesh = one draw call.

const MITER_LIMIT := 2.0

## `ids` (optional, one entry per polyline, 0..65535) switches to the classed encoding used by border_line.gdshader:
## colour = (side*0.5+0.5, id >> 8, id & 255) / 255, so the id and the side survive 8-bit vertex colours.
static func build(lines: Array, ids: PackedInt32Array = PackedInt32Array()) -> ArrayMesh:
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var classed := not ids.is_empty()
	for li in lines.size():
		var v: PackedVector2Array = lines[li]
		var n := v.size()
		if n < 2:
			continue
		var hi := 0.0
		var lo := 0.0
		if classed:
			hi = float(ids[li] >> 8) / 255.0
			lo = float(ids[li] & 255) / 255.0
		var closed := n > 3 and v[0].is_equal_approx(v[n - 1])
		var base := verts.size()
		for i in n:
			var p := v[i]
			var d0 := Vector2.ZERO
			var d1 := Vector2.ZERO
			if i > 0:
				d0 = (p - v[i - 1]).normalized()
			elif closed:
				d0 = (p - v[n - 2]).normalized()
			if i < n - 1:
				d1 = (v[i + 1] - p).normalized()
			elif closed:
				d1 = (v[1] - p).normalized()
			if d0 == Vector2.ZERO:
				d0 = d1
			if d1 == Vector2.ZERO:
				d1 = d0
			var n0 := Vector2(-d0.y, d0.x)
			var n1 := Vector2(-d1.y, d1.x)
			var m := n0 + n1
			var m_len := m.length()
			var nm: Vector2
			if m_len < 0.0001:
				nm = n0
			else:
				m /= m_len
				nm = m * minf(1.0 / maxf(m.dot(n0), 0.0001), MITER_LIMIT)
			verts.append(p)
			verts.append(p)
			uvs.append(nm)
			uvs.append(-nm)
			if classed:
				cols.append(Color(1, hi, lo, 1))
				cols.append(Color(0, hi, lo, 1))
			else:
				cols.append(Color(1, 0, 0, 1))
				cols.append(Color(-1, 0, 0, 1))
		for i in n - 1:
			var a := base + 2 * i
			idx.append_array(PackedInt32Array([a, a + 1, a + 2, a + 1, a + 3, a + 2]))
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh
