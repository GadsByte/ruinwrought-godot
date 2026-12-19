extends RefCounted

# Authored offset-coordinate layouts. Each spawn list is ordered front to rear.
const MAPS = {
 3: {
  "dimensions": Vector2i(11, 10),
  "spawns": [
   [Vector2i(4, 1), Vector2i(3, 1), Vector2i(5, 0), Vector2i(6, 0), Vector2i(2, 1), Vector2i(4, 0), Vector2i(3, 0), Vector2i(2, 0), Vector2i(5,1)],
   [Vector2i(9, 6), Vector2i(9, 7), Vector2i(9, 8), Vector2i(10, 6), Vector2i(10, 8), Vector2i(10, 7), Vector2i(9, 9), Vector2i(10, 9), Vector2i(8,9)],
   [Vector2i(1, 7), Vector2i(1, 6), Vector2i(0, 7), Vector2i(1, 8), Vector2i(1, 9), Vector2i(0, 6), Vector2i(0, 8), Vector2i(0, 9), Vector2i(2,8)],
  ],
  "objectives": [Vector2i(5, 6), Vector2i(4, 4), Vector2i(6, 3)],
  "hazards": [Vector2i(7, 3), Vector2i(5, 7), Vector2i(2, 3)]
 },
 4: {
  "dimensions": Vector2i(12, 12),
  "spawns": [
   [Vector2i(5, 1), Vector2i(6, 1), Vector2i(4, 1), Vector2i(7, 1), Vector2i(6, 0), Vector2i(5, 0), Vector2i(7, 0), Vector2i(4, 0), Vector2i(3,1)],
   [Vector2i(10, 6), Vector2i(10, 4), Vector2i(10, 5), Vector2i(10, 7), Vector2i(11, 6), Vector2i(11, 4), Vector2i(11, 5), Vector2i(11, 7), Vector2i(10,3)],
   [Vector2i(6, 10), Vector2i(5, 10), Vector2i(7, 10), Vector2i(4, 10), Vector2i(5, 11), Vector2i(6, 11), Vector2i(4, 11), Vector2i(7, 11), Vector2i(8,10)],
   [Vector2i(1, 5), Vector2i(1, 7), Vector2i(1, 6), Vector2i(1, 4), Vector2i(0, 5), Vector2i(0, 7), Vector2i(0, 6), Vector2i(0, 4), Vector2i(1,8)],
  ],
  "objectives": [Vector2i(5, 7), Vector2i(4, 6), Vector2i(6, 4), Vector2i(7, 5)],
  "hazards": [Vector2i(7, 3), Vector2i(8, 8), Vector2i(4, 8), Vector2i(3, 3)]
 },
 5: {
  "dimensions": Vector2i(13, 12),
  "spawns": [
   [Vector2i(6, 1), Vector2i(5, 1), Vector2i(7, 1), Vector2i(4, 1), Vector2i(6, 0), Vector2i(7, 0), Vector2i(5, 0), Vector2i(8, 0), Vector2i(4,0)],
   [Vector2i(11, 4), Vector2i(11, 5), Vector2i(11, 2), Vector2i(11, 3), Vector2i(12, 4), Vector2i(12, 5), Vector2i(12, 2), Vector2i(12, 3), Vector2i(11,1)],
   [Vector2i(8, 10), Vector2i(9, 10), Vector2i(8, 11), Vector2i(10, 10), Vector2i(9, 11), Vector2i(11, 10), Vector2i(10, 11), Vector2i(11, 11), Vector2i(12,10)],
   [Vector2i(4, 10), Vector2i(3, 10), Vector2i(4, 11), Vector2i(3, 11), Vector2i(2, 10), Vector2i(2, 11), Vector2i(1, 10), Vector2i(1, 11), Vector2i(1,9)],
   [Vector2i(1, 5), Vector2i(1, 3), Vector2i(1, 4), Vector2i(0, 5), Vector2i(1, 2), Vector2i(0, 3), Vector2i(0, 4), Vector2i(0, 2), Vector2i(0,1)],
  ],
  "objectives": [Vector2i(6, 7), Vector2i(5, 6), Vector2i(5, 4), Vector2i(7, 4), Vector2i(8, 6)],
  "hazards": [Vector2i(7, 3), Vector2i(9, 6), Vector2i(6, 9), Vector2i(4, 6), Vector2i(4, 3)]
 },
 6: {
  "dimensions": Vector2i(14, 12),
  "spawns": [
   [Vector2i(6, 1), Vector2i(5, 1), Vector2i(4, 1), Vector2i(6, 0), Vector2i(3, 1), Vector2i(5, 0), Vector2i(4, 0), Vector2i(3, 0), Vector2i(7,0)],
   [Vector2i(10, 1), Vector2i(10, 0), Vector2i(11, 1), Vector2i(11, 0), Vector2i(12, 1), Vector2i(12, 0), Vector2i(13, 1), Vector2i(13, 0), Vector2i(13,2)],
   [Vector2i(12, 6), Vector2i(12, 5), Vector2i(12, 7), Vector2i(13, 6), Vector2i(13, 8), Vector2i(13, 5), Vector2i(13, 7), Vector2i(13, 9), Vector2i(12,8)],
   [Vector2i(7, 10), Vector2i(8, 10), Vector2i(9, 10), Vector2i(7, 11), Vector2i(10, 10), Vector2i(8, 11), Vector2i(9, 11), Vector2i(10, 11), Vector2i(6,11)],
   [Vector2i(3, 10), Vector2i(3, 11), Vector2i(2, 10), Vector2i(2, 11), Vector2i(1, 10), Vector2i(1, 11), Vector2i(0, 10), Vector2i(0, 11), Vector2i(0,9)],
   [Vector2i(1, 5), Vector2i(1, 6), Vector2i(1, 4), Vector2i(0, 5), Vector2i(0, 3), Vector2i(0, 6), Vector2i(0, 4), Vector2i(0, 2), Vector2i(1,3)],
  ],
  "objectives": [Vector2i(6, 7), Vector2i(5, 7), Vector2i(5, 5), Vector2i(7, 4), Vector2i(8, 4), Vector2i(8, 6)],
  "hazards": [Vector2i(8, 3), Vector2i(9, 5), Vector2i(8, 8), Vector2i(5, 8), Vector2i(4, 6), Vector2i(5, 3)]
 },
 7: {
  "dimensions": Vector2i(15, 14),
  "spawns": [
   [Vector2i(7, 1), Vector2i(6, 1), Vector2i(8, 1), Vector2i(9, 1), Vector2i(7, 0), Vector2i(8, 0), Vector2i(6, 0), Vector2i(9, 0), Vector2i(10,0)],
   [Vector2i(13, 4), Vector2i(13, 2), Vector2i(13, 3), Vector2i(14, 4), Vector2i(14, 2), Vector2i(13, 1), Vector2i(14, 3), Vector2i(14, 1), Vector2i(12,1)],
   [Vector2i(13, 8), Vector2i(13, 10), Vector2i(13, 9), Vector2i(14, 8), Vector2i(13, 11), Vector2i(14, 10), Vector2i(14, 9), Vector2i(14, 11), Vector2i(13,7)],
   [Vector2i(7, 12), Vector2i(8, 12), Vector2i(9, 12), Vector2i(10, 12), Vector2i(7, 13), Vector2i(8, 13), Vector2i(9, 13), Vector2i(10, 13), Vector2i(6,13)],
   [Vector2i(3, 12), Vector2i(3, 13), Vector2i(2, 12), Vector2i(2, 13), Vector2i(1, 12), Vector2i(1, 13), Vector2i(0, 12), Vector2i(0, 13), Vector2i(4,12)],
   [Vector2i(1, 7), Vector2i(1, 5), Vector2i(1, 6), Vector2i(1, 8), Vector2i(0, 7), Vector2i(0, 5), Vector2i(0, 6), Vector2i(0, 8), Vector2i(0,9)],
   [Vector2i(3, 1), Vector2i(2, 1), Vector2i(3, 0), Vector2i(1, 2), Vector2i(1, 1), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(0,0)],
  ],
  "objectives": [Vector2i(7, 8), Vector2i(6, 8), Vector2i(6, 6), Vector2i(6, 5), Vector2i(7, 5), Vector2i(9, 6), Vector2i(8, 7)],
  "hazards": [Vector2i(8, 4), Vector2i(10, 6), Vector2i(9, 8), Vector2i(7, 9), Vector2i(5, 8), Vector2i(5, 6), Vector2i(6, 4)]
 },
 8: {
  "dimensions": Vector2i(16, 14),
  "spawns": [
   [Vector2i(7, 1), Vector2i(8, 1), Vector2i(6, 1), Vector2i(5, 1), Vector2i(8, 0), Vector2i(7, 0), Vector2i(9, 0), Vector2i(6, 0), Vector2i(9,1)],
   [Vector2i(11, 1), Vector2i(12, 1), Vector2i(12, 0), Vector2i(14, 2), Vector2i(13, 1), Vector2i(13, 0), Vector2i(14, 1), Vector2i(14, 0), Vector2i(15,0)],
   [Vector2i(14, 6), Vector2i(14, 8), Vector2i(14, 7), Vector2i(14, 5), Vector2i(15, 6), Vector2i(15, 8), Vector2i(15, 7), Vector2i(15, 5), Vector2i(14,9)],
   [Vector2i(12, 12), Vector2i(11, 13), Vector2i(13, 12), Vector2i(12, 13), Vector2i(14, 12), Vector2i(13, 13), Vector2i(14, 13), Vector2i(15, 13), Vector2i(15,12)],
   [Vector2i(8, 12), Vector2i(7, 12), Vector2i(9, 12), Vector2i(10, 12), Vector2i(7, 13), Vector2i(8, 13), Vector2i(6, 13), Vector2i(9, 13), Vector2i(6,12)],
   [Vector2i(4, 12), Vector2i(3, 12), Vector2i(3, 13), Vector2i(1, 11), Vector2i(2, 12), Vector2i(2, 13), Vector2i(1, 12), Vector2i(1, 13), Vector2i(0,13)],
   [Vector2i(1, 7), Vector2i(1, 5), Vector2i(1, 6), Vector2i(1, 8), Vector2i(0, 7), Vector2i(0, 5), Vector2i(0, 6), Vector2i(0, 8), Vector2i(1,4)],
   [Vector2i(3, 1), Vector2i(4, 0), Vector2i(2, 1), Vector2i(3, 0), Vector2i(1, 1), Vector2i(2, 0), Vector2i(1, 0), Vector2i(0, 0), Vector2i(0,1)],
  ],
  "objectives": [Vector2i(8, 8), Vector2i(7, 8), Vector2i(6, 6), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5), Vector2i(9, 7), Vector2i(9, 8)],
  "hazards": [Vector2i(9, 4), Vector2i(10, 5), Vector2i(10, 8), Vector2i(8, 9), Vector2i(6, 9), Vector2i(5, 8), Vector2i(5, 5), Vector2i(7, 4)]
 },
}

static func dimensions(n: int) -> Vector2i:
 return Vector2i(9, 8) if n == 2 else MAPS[n].dimensions

static func layout(n: int) -> Dictionary:
 if n != 2: return MAPS[n]
 # Preserve the existing 1v1 deployment, hazards and opposite objectives.
 var top = [Vector2i(2,1), Vector2i(4,1), Vector2i(6,1), Vector2i(3,1), Vector2i(5,1), Vector2i(4,0), Vector2i(2,0), Vector2i(6,0), Vector2i(3,0), Vector2i(5,0)]
 var bottom = top.map(func(p): return Vector2i(8-p.x, 7-p.y))
 return {"dimensions": Vector2i(9,8), "spawns": [top,bottom], "objectives": [Vector2i(4,4),Vector2i(4,3)], "hazards": [Vector2i(1,3),Vector2i(7,3),Vector2i(1,4),Vector2i(7,4)]}
