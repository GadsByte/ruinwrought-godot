extends RefCounted
const N=["Verdigris Crucible","Ossuary Dominion","Ivory Inquisition","Hollow Court","Ashen Covenant","Ironbound","Thorn Communion","Veilborn","Gallows Company"]
const R=["Grunt","Ranger","Healer","Heavy","Captain","Specialist"]
const F=[
"Crucible Warder|Venom Slinger|Flesh Alchemist|Vitriol Projector|Grand Artificer|Siege Engineer",
"Sepulchral Legionary|Marrow Archer|Gravebinder|Cinderforged Behemoth|Death Praetor|Tomb Herald",
"Penitent Knight|Divine Marksman|Sacred Confessor|Cathedral Sentinel|High Inquisitor|Standard Bearer",
"Blood Thrall|Blood Hexer|Sanguine Priest|Crimson Abomination|Hollow Monarch|Blood Harvester",
"Rune Acolyte|Void Caster|Soul Weaver|Rift Horror|Archmagister|Rift Adept",
"Iron Husk|Bolt Automaton|Forge Keeper|Siege Colossus|Iron Sovereign|Armoursmith",
"Rootbound Stalker|Thornspitter|Mycelial Shepherd|Ancient Entombed|Rotfather|Briar Warden",
"Wraithblade|Soul Hunter|Soul Lantern|Dread Spectre|Forgotten King|Shadow Walker",
"Company Guard|Gallows Arbalist|Field Surgeon|Iron Executioner|Huntsmaster|Pathfinder"]
const HELP=[
["Cleanse kills","Venom","Save adjacent ally by choice at 1 HP once","Arc hits three adjacent hexes","Armour +1","Grant cover"],
["Evade after hit by choice","Marrow","Raise fallen Legionary at 3 HP","Push or pin on collision","Damage +1","Clear pin and grant +1 MP"],
["Paired knights gain +1","Divine","Group heal","Adjacent allies resist 1","Damage +2","Grant +1 attack"],
["Heal 2 on kill","Blood","Trade 2 HP to heal 4","Enraged +2 below 6 HP","Drain 2 on hit","Trade 2 HP to heal 4"],
["Slow on hit","Void","Swap with ally","Pull at range 2","Create hazard","Blink to empty hex"],
["Anchored","Bolt","Full repair","Ignore cover","Speed +2","Grant armour"],
["Slow on hit","Thorn","Group heal","Pull at range 2","Create mire","Create mire"],
["Phase through a unit","Soul","Swap with ally","Slow by 2","Speed +2","Blink to empty hex"],
["Company infantry","Slow on hit","Heal 5","Retaliate for 2","Damage +1","Mark enemy +1 damage"]]
const HISTORY=[
 "When the waters of Veyr began eating away at living flesh, Isera Vann gathered the surviving healers. Their successors believe the body must change if life is to endure.",
 "Namar’s archives tell of soldiers who kept answering roll call after death. To the Dominion, citizenship carries duties that outlast the body.",
 "After the Divine Silence, the faithful still gathered for judgement. The Inquisition took on the duty of keeping sacred order in a world where the gods no longer answered.",
 "The houses of the Hollow Court call the catastrophe the First Awakening. Their lords kept their titles and memories across the centuries, at the cost of a constant thirst for living blood.",
 "The scholars of the Covenant call the catastrophe the Breach. Where others saw the laws of nature fail, they saw a chance to rewrite them.",
 "In a city of foundries, craftsmen tried to preserve the knowledge of dying colleagues. Today the Ironbound carry their memories into battle in bodies of forged metal.",
 "The groves remember the Reckoning through a web of living roots. Those who join the Communion share in its strength, though some struggle to remember which thoughts were once their own.",
 "The Veilborn remember streets that no longer exist. For these wandering spirits, a single witness who remembers a lost home can keep it from disappearing forever.",
 "The Company traces its beginnings to a garrison of deserters. Its monster hunters leave the cause of the Fall to scholars. What matters to them is who promised to guard the road home."
]
const TACTICS=[
 "Form up for Bulwark, then push forward. Heal wounded allies and burn enemy remains before a Gravebinder can reach them.",
 "Use the Behemoth to break enemy lines. Evade retaliation, recover fallen troops and time the Praetor’s order before a coordinated attack.",
 "Keep Knights in pairs beside the Sentinel. Use the Inquisitor’s order before the line advances, then regroup around the Confessor for healing.",
 "Leave weakened enemies for wounded Thralls to finish. Spend the Harvester’s health to keep the front line alive, then use the Monarch to recover health on hits.",
 "Slow the front rank and open a straight lane for the Horror to pull an enemy in. Place a hazard behind them to cut off their retreat.",
 "Keep the Forge Keeper close to the Colossus. Use the Sovereign’s speed boost to close the gap before the enemy can surround your slower troops.",
 "Lay mire across the enemy’s approach. Slow anyone who gets through and drag isolated targets towards your waiting Stalkers.",
 "Slip through occupied hexes to reach the back line. Swap a vulnerable ally out of trouble and slow pursuit with the Spectre.",
 "Arbalists replace every Grunt in this army. Mark one target with the Pathfinder, then focus your shots. Move into clear firing lanes before shooting."
]
const DOSSIER=[
 [
 "Warders guard the surgeons of Veyr. Scorch the Fallen cleanses a slain enemy’s remains, preventing resurrection this round.",
 "Venom Slingers keep threats away from the surgical lines. A shot at range 2–3 requires clear sight and ends movement. Adjacent attacks leave movement available.",
 "Flesh Alchemists carry the work of Veyr into battle. Purge heals yourself or an adjacent ally for 1d4 once per round. From round 2, Final Intervention can save an adjacent ally at 1 HP once per battle.",
 "The Projector turns corrosive reagents into a weapon. Choose melee or aim Arc at an adjacent hex. Deal 1d6+2 ahead and 1d4 on either side to enemies. Both modes share one attack.",
 "The Artificer prepares the line for a costly advance. From round 2, use Bulwark once per battle. Other allies within two hexes take 1 less attack damage for the round, even after moving away.",
 "Siege Engineers shelter the Crucible’s advance. Once per round, use Skill on an adjacent ally to grant half cover until round end."
 ],
 [
 "A Legionary’s service survives the grave. Once per round after surviving a damaging hit, choose a free adjacent step or decline. Pinned troops cannot evade. Hazards still hurt.",
 "Marrow Archers cover the advancing dead. Ranged shots at 2–3 hexes need clear sight and end movement. Adjacent attacks leave movement available.",
 "Gravebinders restore the ranks. Heal yourself or an adjacent ally for 1d4. From round 2, instead use Skill once per battle to raise an uncleansed Legionary corpse anywhere at 3 HP. It acts next round.",
 "A Behemoth clears a path for the legion. Cinderfist pushes a surviving foe one hex after dealing damage. A blocked push pins on 5–6. Try forcing a foe onto a hazard.",
 "The Praetor’s word carries the authority of Namar. From round 2, use Imperial Mandate once per battle. Other allies within two hexes gain +1 attack damage for the round, even after leaving formation.",
 "Tomb Heralds recall soldiers to duty. Once per round use Skill on an adjacent ally to clear Pin and grant +1 MP for the round."
 ],
 ["Gain +1 attack damage while adjacent to another Penitent Knight. Keep the pair together as they advance.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill on your own hex to restore 3 HP to each adjacent ally. Skill is available once per battle from round 2.","Adjacent allies take 1 less attack damage. Stand beside the Knights to protect them while they hold formation.","Grant other allies within two hexes +2 attack damage for the round. Issue the order before they break formation. Skill is available once per battle from round 2.","Grant an adjacent ally +1 attack damage for the round. Choose a fighter who still has an attack available."],
 ["Recover 2 HP on a kill. Seek out a wounded enemy when your Thrall needs to recover health.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill to spend 2 HP and restore 4 HP to a wounded adjacent ally. You need at least 3 HP. Skill is available once per battle from round 2.","At 5 HP or less, deal 2 extra attack damage. Consider striking before the Priest heals you above the threshold.","Other allies within two hexes recover 2 HP on each hit this round. Activate before your wounded fighters attack. Skill is available once per battle from round 2.","Spend 2 HP to restore 4 HP to a wounded adjacent ally. Keep at least 3 HP available before attempting the transfer."],
 ["On a damaging hit, slow the survivor by 1 MP. Strike before the enemy moves to limit their escape.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill to exchange places with an adjacent ally. Skill is available once per battle from round 2.","Instead of attacking, pull an enemy two hexes away one step towards you. Choose a straight line with an empty hex between you.","Create a hazard on empty ground within two hexes. Block a retreat or punish an enemy who takes the shortest route. Skill is available once per battle from round 2.","Blink to an empty hex within three steps. Cross a crowded line to threaten an exposed flank."],
 ["Iron Husks resist the Behemoth’s push. Use their extra health to hold a contested hex while reinforcements catch up.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill to fully repair an adjacent wounded ally. Save it for a badly damaged Colossus. Skill is available once per battle from round 2.","Ignore cover when attacking. Send the Colossus against enemies who rely on protection to hold their ground.","Grant other allies within two hexes +2 speed for the round. Give slower allies a head start before they move. Skill is available once per battle from round 2.","Grant an adjacent ally 1 armour for the round. Protect a front-line fighter before the enemy can strike."],
 ["On a damaging hit, slow the survivor by 1 MP. Strike before the enemy moves to limit their escape.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill on your own hex to restore 3 HP to each adjacent ally. Skill is available once per battle from round 2.","Instead of attacking, pull an enemy two hexes away one step towards you. Choose a straight line with an empty hex between you.","Place mire on an empty ground hex within two steps. Choose a narrow approach to make the enemy spend extra movement. Skill is available once per battle from round 2.","Place mire on an empty ground hex within two steps. Choose a narrow approach to make the enemy spend extra movement."],
 ["Move through an occupied hex to land directly beyond it. Pay the landing cost plus 1 MP and keep the destination clear.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill to exchange places with an adjacent ally. Skill is available once per battle from round 2.","Slow a surviving target by 2 MP on hit. Strike a mobile enemy before it can reach your fragile allies.","Grant other allies within two hexes +2 speed for the round. Give slower allies a head start before they move. Skill is available once per battle from round 2.","Blink to an empty hex within three steps. Cross a crowded line to threaten an exposed flank."],
 ["","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available. Hits slow survivors by 1 MP.","Heal yourself or an adjacent ally for 1d4. Use Skill to restore 5 HP to a wounded adjacent ally. Skill is available once per battle from round 2.","Retaliate for 2 damage when you survive an adjacent attack. Keep enemies close and shield the firing line.","Grant other allies within two hexes +1 attack damage for the round. Gather your Arbalists before calling the volley. Skill is available once per battle from round 2.","Mark an enemy within four hexes to increase the damage it takes by 1. Pick a target several Arbalists can reach."]
]
static func profile(f,k,b):
 var h=[6,5,6,10,12,5][k]
 if f==5 and k in [0,3]:h+=1 if k==0 else 2
 if f==7 and k in [0,3]:h-=1
 var m=[3,3,2,2,3,3][k]
 if f==5 and k in [0,3,4]:m-=1
 if f==7 or (f==8 and k==2):m+=1
 var name=F[f].split("|")[k]
 var skill=HELP[f][k]
 if k==1:skill="Range 1–3 • firing locks movement. "+skill
 if f==0 and k==3 and b:
  name="Crucible Breaker"
  skill="+1 after moving two steps"
  m=3
 return {"name":name,"help":skill,"hp":h,"mp":m}
