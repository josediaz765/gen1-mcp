-- Gen1 companion moves: 71 emotes, 19 sword moves and 12 gun moves for R6 and R15 characters, with a sword, a gun that shoots, sounds and effects.
--
--   local Moves = loadstring(game:HttpGet("https://raw.githubusercontent.com/josediaz765/gen1-mcp/main/companion/CompanionMoves.luau"))()
--   local actor = Moves.new(game.Players.LocalPlayer.Character)
--   actor:Play("backflip")
--   actor:Play("super combo")
--   actor:Play("burst",{At=workspace.Target})
--   actor:Stop()
--
-- What it moves is only seen on this screen. The README next to this file lists every move and option.
local run,players,tweens=game:GetService("RunService"),game:GetService("Players"),game:GetService("TweenService")
local rad,clamp=math.rad,math.clamp
local V,C=Vector3.new,CFrame.new
local none=CFrame.identity
-- Format changes when a hub has to be changed as well to use this file.
local kit={Version="2.0.0",Format=1,Source="https://raw.githubusercontent.com/josediaz765/gen1-mcp/main/companion/",Folder="XLQPGen1Modules",Moves={}}

-- Poses are written once for both bodies. Angles are degrees in the frame of the part a joint hangs on: pitch + lifts an arm or a leg forward,
-- yaw + turns left, roll + lifts the right arm out. rhand and lhand are places for the hands, in studs from the middle of the chest.
local joints={
	R15={root="Root",waist="Waist",neck="Neck",rs="RightShoulder",ls="LeftShoulder",re="RightElbow",le="LeftElbow",rw="RightWrist",lw="LeftWrist",rh="RightHip",lh="LeftHip",rk="RightKnee",lk="LeftKnee",ra="RightAnkle",la="LeftAnkle"},
	R6={root="RootJoint",neck="Neck",rs="Right Shoulder",ls="Left Shoulder",rh="Right Hip",lh="Left Hip"},
}
local eases={
	s=function(t) return t*t*(3-2*t) end,
	o=function(t) t=1-t return 1-t*t*t end,
	i=function(t) return t*t*t end,
	l=function(t) return t end,
	b=function(t) t-=1 return 1+2.4*t*t*t+1.4*t*t end,
}

-- ---------- the moves
-- A frame is {time, how it gets there, joint={pitch,yaw,roll}, root={pitch,yaw,roll,x,y,z}, squat={studs}, rhand={x,y,z}}.
-- full: joints without a frame stand straight. low: it goes down to the floor. from: a loop starts here.
local moves=kit.Moves
local function add(name,facts) facts.Name=name moves[name]=facts end

-- Sword. sword={pitch,yaw,roll}: 0 points where the fist points, -90 makes the blade a longer arm.
local guard={rs={28,8,10},re={58,0,0},sword={-32,0,0},ls={16,-10,-14},le={42,0,0},waist={-4,-14,0},root={0,-14,0,0,0,0},rh={-10,0,5},lh={16,0,-5},squat={.18},neck={2,24,0}}
local function with(base,more) local all={} for key,value in pairs(base) do all[key]=value end for key,value in pairs(more) do all[key]=value end return all end
local function at(time,ease,pose) local frame=with(pose,{}) frame[1],frame[2]=time,ease return frame end
add("hold",{keys={at(0,"s",{rs={24,6,8},re={52,0,0},sword={-34,0,0}}),at(1.6,"s",{rs={27,6,9},re={55,0,0},sword={-30,0,0}}),at(3.2,"s",{rs={24,6,8},re={52,0,0},sword={-34,0,0}})},len=3.2,loop=true,sword=true})
add("slash",{len=.62,full=true,sword=true,swing={.13,.36},sounds={{.13,"slash"}},step={.12,.28,1.6},keys={
	at(0,"s",guard),
	at(.14,"o",with(guard,{rs={142,-14,34},re={48,0,0},sword={-28,0,-30},waist={8,-38,4},root={2,-18,0,0,0,.1},ls={48,-20,-10},neck={0,40,0},squat={.12}})),
	at(.27,"i",with(guard,{rs={80,44,0},re={8,0,0},sword={-70,0,-46},waist={-14,38,-4},root={-6,14,0,0,0,-.25},ls={-22,0,-38},le={30,0,0},neck={6,-40,0},rh={-26,0,6},lh={32,0,-4},squat={.4}})),
	at(.42,"o",with(guard,{rs={62,66,0},re={20,0,0},sword={-66,0,-54},waist={-16,50,-5},root={-6,18,0,0,0,-.3},ls={-28,0,-42},le={34,0,0},neck={6,-50,0},rh={-28,0,6},lh={32,0,-4},squat={.42}})),
	at(.62,"s",guard)}})
add("backslash",{len=.6,full=true,sword=true,swing={.12,.34},sounds={{.12,"slash"}},step={.1,.26,1.6},keys={
	at(0,"s",guard),
	at(.13,"o",with(guard,{rs={76,74,0},re={62,0,0},sword={-46,0,90},waist={-4,48,0},root={0,16,0,0,0,0},ls={10,0,-30},neck={2,-50,0},squat={.2}})),
	at(.26,"i",with(guard,{rs={86,-18,26},re={4,0,0},sword={-82,0,90},waist={-6,-34,0},root={-4,-18,0,0,0,-.2},ls={-20,10,-34},neck={2,44,0},rh={-22,0,7},lh={28,0,-6},squat={.36}})),
	at(.4,"o",with(guard,{rs={78,-34,54},re={10,0,0},sword={-84,0,90},waist={-4,-48,0},root={-4,-24,0,0,0,-.2},ls={-24,10,-36},neck={2,54,0},rh={-22,0,7},lh={28,0,-6},squat={.36}})),
	at(.6,"s",guard)}})
add("overhead",{len=.78,full=true,sword=true,swing={.24,.44},stop={{.39,.05}},sounds={{.22,"heavy"}},effects={{.38,"sparks",5}},step={.2,.36,2},keys={
	at(0,"s",guard),
	at(.24,"o",with(guard,{rs={172,0,8},re={62,0,0},ls={166,-16,-4},le={70,0,0},sword={-10,0,0},waist={16,0,0},root={5,0,0,0,.1,.1},neck={8,0,0},rh={-14,0,5},lh={10,0,-5},squat={0}})),
	at(.38,"i",with(guard,{rs={84,18,0},re={8,0,0},ls={86,-34,0},le={12,0,0},sword={-78,0,0},waist={-34,0,0},root={-10,0,0,0,-.1,-.3},neck={18,0,0},rh={-30,0,6},lh={44,0,-6},squat={.62}})),
	at(.54,"o",with(guard,{rs={82,18,0},re={8,0,0},ls={84,-34,0},le={12,0,0},sword={-78,0,0},waist={-37,0,0},root={-10,0,0,0,-.1,-.3},neck={20,0,0},rh={-30,0,6},lh={44,0,-6},squat={.66}})),
	at(.78,"s",guard)}})
add("uppercut",{len=.82,full=true,sword=true,swing={.2,.42},sounds={{.2,"slash"}},keys={
	at(0,"s",guard),
	at(.2,"o",with(guard,{rs={-26,-6,18},re={16,0,0},sword={-80,0,0},waist={-26,-30,0},root={-4,-12,0,0,0,0},ls={40,-10,-10},squat={.8},rh={0,0,6},lh={0,0,-6}})),
	at(.36,"i",with(guard,{rs={150,8,4},re={10,0,0},sword={-70,0,180},waist={10,22,0},root={6,10,0,0,1.1,-.3},ls={-24,0,-30},squat={0},rh={-20,0,4},rk={-20,0,0},lh={38,0,-4},lk={-62,0,0}})),
	at(.5,"o",with(guard,{rs={172,4,8},re={12,0,0},sword={-60,0,180},waist={14,26,0},root={7,12,0,0,1.35,-.3},ls={-28,0,-34},squat={0},rh={-16,0,4},rk={-24,0,0},lh={34,0,-4},lk={-58,0,0}})),
	at(.68,"i",with(guard,{rs={80,0,14},re={40,0,0},sword={-40,0,60},waist={-8,0,0},squat={.5},rh={0,0,5},lh={0,0,-5}})),
	at(.82,"s",guard)}})
add("thrust",{len=.62,full=true,sword=true,swing={.16,.34},sounds={{.16,"lunge"}},step={.14,.27,4},keys={
	at(0,"s",guard),
	at(.16,"o",with(guard,{rs={-34,0,12},re={112,0,0},sword={-82,0,0},waist={0,-42,0},root={4,-20,0,0,0,.3},ls={74,-8,-6},le={14,0,0},neck={0,56,0},squat={.3},rh={-18,0,6},lh={16,0,-4}})),
	at(.27,"i",with(guard,{rs={88,2,2},re={2,0,0},sword={-88,0,0},waist={-8,36,0},root={-12,16,0,0,0,-.5},ls={-30,0,-32},le={16,0,0},neck={12,-46,0},squat={.5},rh={-42,0,6},lh={48,0,-4}})),
	at(.42,"s",with(guard,{rs={88,2,2},re={2,0,0},sword={-88,0,0},waist={-8,38,0},root={-12,16,0,0,0,-.5},ls={-32,0,-34},le={16,0,0},neck={12,-48,0},squat={.52},rh={-42,0,6},lh={48,0,-4}})),
	at(.62,"s",guard)}})
add("spin slash",{len=.86,full=true,sword=true,swing={.16,.6},sounds={{.16,"slash"},{.36,"heavy"}},effects={{.34,"wind"}},keys={
	at(0,"s",guard),
	at(.16,"o",with(guard,{rs={84,-10,60},re={12,0,0},sword={-78,0,-90},waist={0,-34,0},root={0,-46,0,0,0,0},ls={60,-10,-20},squat={.45}})),
	at(.6,"s",with(guard,{rs={86,0,74},re={2,0,0},sword={-86,0,-90},waist={-4,16,0},root={0,338,0,0,.1,0},ls={50,-10,-54},le={20,0,0},rh={-6,0,12},lh={26,0,-8},lk={-40,0,0},neck={0,20,0},squat={.12}})),
	at(.72,"o",with(guard,{rs={78,30,30},re={8,0,0},sword={-82,0,-90},waist={-8,30,0},root={0,352,0,0,0,0},ls={-10,0,-44},neck={4,-20,0},squat={.5}})),
	at(.86,"s",with(guard,{root={0,346,0,0,0,0}}))}})
add("dash",{len=.86,full=true,sword=true,swing={.2,.42},trail={.18,.42},sounds={{.18,"lunge"}},step={.2,.36,14},keys={
	at(0,"s",guard),
	at(.2,"o",with(guard,{rs={88,74,0},re={58,0,0},sword={-46,0,90},waist={-26,40,0},root={-8,20,0,0,0,.2},ls={-10,0,-24},squat={.85},neck={20,-50,0},rh={-6,0,6},lh={12,0,-6}})),
	at(.34,"i",with(guard,{rs={84,-20,46},re={2,0,0},sword={-84,0,90},waist={-20,-30,0},root={-16,-12,0,0,0,-.4},ls={-40,0,-40},squat={.7},neck={24,36,0},rh={-44,0,6},lh={44,0,-6}})),
	at(.62,"s",with(guard,{rs={76,-34,62},re={6,0,0},sword={-84,0,90},waist={-20,-38,0},root={-14,-14,0,0,0,-.4},ls={-44,0,-42},squat={.74},neck={22,46,0},rh={-44,0,6},lh={44,0,-6}})),
	at(.86,"s",guard)}})
add("slam",{len=1.28,full=true,sword=true,swing={.5,.76},stop={{.73,.1}},sounds={{.24,"lunge"},{.56,"heavy"},{.72,"slam"}},effects={{.72,"ring",4.6},{.72,"rocks",4.6},{.72,"sparks",5}},step={.3,.7,3},keys={
	at(0,"s",guard),
	at(.22,"o",with(guard,{rs={-20,0,16},re={30,0,0},sword={-70,0,0},ls={-24,0,-16},waist={-24,0,0},root={-6,0,0,0,0,0},squat={.95},rh={0,0,6},lh={0,0,-6}})),
	at(.5,"o",with(guard,{rs={176,0,6},re={66,0,0},ls={170,-14,-4},le={74,0,0},sword={0,0,0},waist={20,0,0},root={12,0,0,0,4.6,0},rh={-22,0,4},rk={-70,0,0},lh={26,0,-4},lk={-80,0,0},neck={-6,0,0},squat={0}})),
	at(.72,"i",with(guard,{rs={93,18,0},re={6,0,0},ls={95,-34,0},le={12,0,0},sword={-65,0,0},waist={-44,0,0},root={-12,0,0,0,-.1,-.3},rh={-30,0,7},lh={48,0,-6},neck={26,0,0},squat={.95}})),
	at(1.0,"s",with(guard,{rs={92,18,0},re={6,0,0},ls={94,-34,0},le={12,0,0},sword={-65,0,0},waist={-46,0,0},root={-12,0,0,0,-.1,-.3},rh={-30,0,7},lh={48,0,-6},neck={28,0,0},squat={.98}})),
	at(1.28,"s",guard)}})
add("block",{len=1.5,full=true,sword=true,stop={{.43,.06}},sounds={{.42,"clash"}},effects={{.42,"sparks",2.4,1.2}},keys={
	at(0,"s",guard),
	at(.18,"o",with(guard,{rs={84,34,0},re={66,0,0},sword={-26,86,0},ls={88,-20,0},le={50,0,0},waist={4,0,0},root={2,-8,0,0,0,.1},squat={.4},neck={-4,8,0}})),
	at(.42,"s",with(guard,{rs={84,34,0},re={66,0,0},sword={-26,86,0},ls={88,-20,0},le={50,0,0},waist={4,0,0},root={2,-8,0,0,0,.1},squat={.42},neck={-4,8,0}})),
	at(.5,"o",with(guard,{rs={92,34,0},re={78,0,0},sword={-20,86,0},ls={94,-20,0},le={62,0,0},waist={12,0,0},root={6,-8,0,0,0,.45},squat={.5},neck={-8,8,0}})),
	at(1.1,"s",with(guard,{rs={84,34,0},re={66,0,0},sword={-26,86,0},ls={88,-20,0},le={50,0,0},waist={4,0,0},root={2,-8,0,0,0,.2},squat={.42},neck={-4,8,0}})),
	at(1.5,"s",guard)}})
add("flourish",{len=1.7,full=true,sword=true,swing={.2,1.0},sounds={{.2,"slash"},{.55,"slash"}},keys={
	at(0,"s",guard),
	at(.2,"s",with(guard,{rs={58,-10,30},re={34,0,0},sword={0,0,0},waist={0,-10,0}})),
	at(1.0,"l",with(guard,{rs={66,-14,38},re={26,0,0},sword={-720,0,0},waist={0,-14,0},root={0,-20,0,0,0,0}})),
	at(1.25,"b",with(guard,{rs={150,-8,16},re={6,0,0},sword={-784,0,0},waist={6,8,0},root={0,-4,0,0,.05,0},ls={-10,0,-30},le={20,0,0},neck={14,0,0},squat={.05}})),
	at(1.48,"s",with(guard,{rs={150,-8,16},re={6,0,0},sword={-784,0,0},waist={6,8,0},root={0,-4,0,0,.05,0},ls={-10,0,-30},le={20,0,0},neck={14,0,0},squat={.05}})),
	at(1.7,"s",with(guard,{sword={-752,0,0}}))}})
add("draw",{len=.72,sword=true,grip={{.26,"hand"}},swing={.3,.5},sounds={{.24,"unsheath"}},keys={
	at(0,"s",{rs={0,0,6},re={10,0,0},sword={0,0,0},waist={0,0,0},ls={0,0,-6},le={10,0,0}}),
	at(.24,"o",{rs={176,8,-10},re={74,0,0},sword={62,0,0},waist={8,-14,0},ls={10,0,-20},le={24,0,0}}),
	at(.46,"i",{rs={92,-16,36},re={8,0,0},sword={-72,0,0},waist={-6,-18,0},ls={-14,0,-30},le={24,0,0}}),
	at(.72,"s",{rs={28,8,10},re={58,0,0},sword={-32,0,0},waist={-4,-10,0},ls={8,0,-10},le={24,0,0}})}})
add("sheathe",{len=.8,sword=true,grip={{.5,"back"}},sounds={{.4,"sheath"}},keys={
	at(0,"s",{rs={28,8,10},re={58,0,0},sword={-32,0,0},waist={0,0,0}}),
	at(.24,"s",{rs={120,-10,30},re={20,0,0},sword={-40,0,0},waist={2,-12,0}}),
	at(.5,"s",{rs={176,8,-10},re={74,0,0},sword={62,0,0},waist={8,-14,0}}),
	at(.8,"s",{rs={0,0,5},re={8,0,0},sword={62,0,0},waist={0,0,0}})}})

-- Emotes
local still={rs={0,0,5},ls={0,0,-5},re={8,0,0},le={8,0,0},waist={0,0,0},neck={0,0,0},root={0,0,0,0,0,0},rh={0,0,2},lh={0,0,-2},squat={0}}
add("backflip",{len=1.25,full=true,sounds={{.3,"jump"}},keys={at(0,"s",still),
	at(.24,"o",with(still,{rs={-48,0,12},ls={-48,0,-12},waist={-24,0,0},squat={.85},neck={14,0,0}})),
	at(.4,"i",with(still,{rs={168,0,10},ls={168,0,-10},waist={12,0,0},root={16,0,0,0,1.3,0},neck={16,0,0},rh={-8,0,2},lh={-8,0,-2}})),
	at(.66,"l",with(still,{rs={78,0,8},ls={78,0,-8},re={50,0,0},le={50,0,0},waist={-26,0,0},root={190,0,0,0,4.1,.4},rh={104,0,4},lh={104,0,-4},rk={-122,0,0},lk={-122,0,0},neck={-10,0,0}})),
	at(.9,"l",with(still,{rs={62,0,14},ls={62,0,-14},re={20,0,0},le={20,0,0},waist={-14,0,0},root={336,0,0,0,1.4,.2},rh={44,0,3},lh={44,0,-3},rk={-44,0,0},lk={-44,0,0}})),
	at(1.02,"o",with(still,{rs={48,0,18},ls={48,0,-18},re={24,0,0},le={24,0,0},waist={-26,0,0},root={360,0,0,0,0,0},squat={.8},neck={16,0,0}})),
	at(1.25,"s",with(still,{root={360,0,0,0,0,0}}))}})
add("frontflip",{len=1.25,full=true,sounds={{.3,"jump"}},step={.32,.95,5},keys={at(0,"s",still),
	at(.24,"o",with(still,{rs={-48,0,12},ls={-48,0,-12},waist={-20,0,0},squat={.85},neck={14,0,0}})),
	at(.4,"i",with(still,{rs={170,0,10},ls={170,0,-10},waist={6,0,0},root={-14,0,0,0,1.4,0},rh={-10,0,2},lh={-10,0,-2}})),
	at(.66,"l",with(still,{rs={70,0,6},ls={70,0,-6},re={60,0,0},le={60,0,0},waist={-34,0,0},root={-186,0,0,0,4,0},rh={112,0,4},lh={112,0,-4},rk={-126,0,0},lk={-126,0,0},neck={-20,0,0}})),
	at(.9,"l",with(still,{rs={100,0,20},ls={100,0,-20},waist={-10,0,0},root={-338,0,0,0,1.4,0},rh={34,0,3},lh={34,0,-3},rk={-36,0,0},lk={-36,0,0}})),
	at(1.02,"o",with(still,{rs={62,0,26},ls={62,0,-26},re={20,0,0},le={20,0,0},waist={-22,0,0},root={-360,0,0,0,0,0},squat={.82},neck={12,0,0}})),
	at(1.25,"s",with(still,{root={-360,0,0,0,0,0}}))}})
add("cartwheel",{len=1.3,full=true,step={.2,.98,7,"side"},keys={at(0,"s",still),
	at(.22,"o",with(still,{rs={0,0,168},ls={0,0,-168},re={0,0,0},le={0,0,0},root={0,0,8,0,0,0},rh={0,0,16},lh={0,0,-4}})),
	at(.42,"s",with(still,{rs={0,0,170},ls={0,0,-170},re={0,0,0},le={0,0,0},root={0,0,-92,0,-.5,0},rh={0,0,40},lh={0,0,-42}})),
	at(.62,"l",with(still,{rs={0,0,172},ls={0,0,-172},re={0,0,0},le={0,0,0},root={0,0,-182,0,-.45,0},rh={0,0,48},lh={0,0,-48}})),
	at(.82,"l",with(still,{rs={0,0,170},ls={0,0,-170},re={0,0,0},le={0,0,0},root={0,0,-270,0,-.5,0},rh={0,0,42},lh={0,0,-40}})),
	at(1.0,"o",with(still,{rs={0,0,150},ls={0,0,-150},re={0,0,0},le={0,0,0},root={0,0,-356,0,0,0},rh={0,0,8},lh={0,0,-16}})),
	at(1.3,"s",with(still,{root={0,0,-360,0,0,0}}))}})
add("handstand",{len=3.4,from=.7,loop=true,full=true,low=true,keys={at(0,"s",still),
	at(.26,"o",with(still,{rs={150,0,8},ls={150,0,-8},re={0,0,0},le={0,0,0},waist={-40,0,0},root={-40,0,0,0,-.6,-.4},rh={-10,0,2},lh={50,0,-2},lk={-40,0,0}})),
	at(.7,"s",with(still,{rs={178,0,6},ls={178,0,-6},re={0,0,0},le={0,0,0},root={-180,0,0,0,-.55,0},rh={6,0,5},lh={-6,0,-5},neck={34,0,0}})),
	at(2.05,"s",with(still,{rs={172,0,8},ls={184,0,-8},re={0,0,0},le={0,0,0},root={-180,0,3,0,-.55,0},rh={-22,0,8},lh={24,0,-8},rk={-14,0,0},lk={-20,0,0},neck={34,0,0}})),
	at(3.4,"s",with(still,{rs={178,0,6},ls={178,0,-6},re={0,0,0},le={0,0,0},root={-180,0,0,0,-.55,0},rh={6,0,5},lh={-6,0,-5},neck={34,0,0}}))}})
add("breakdance",{len=1.9,from=.5,loop=true,full=true,low=true,keys={at(0,"s",still),
	at(.5,"s",with(still,{root={82,0,0,0,-2.3,0},rs={20,0,62},ls={20,0,-62},rh={96,0,34},lh={62,0,-34},rk={-10,0,0},lk={-46,0,0},neck={-24,0,0}})),
	at(.85,"l",with(still,{root={82,180,0,0,-2.3,0},rs={20,0,62},ls={20,0,-62},rh={62,0,34},lh={96,0,-34},rk={-46,0,0},lk={-10,0,0},neck={-24,0,0}})),
	at(1.2,"l",with(still,{root={82,360,0,0,-2.3,0},rs={20,0,62},ls={20,0,-62},rh={96,0,34},lh={62,0,-34},rk={-10,0,0},lk={-46,0,0},neck={-24,0,0}})),
	at(1.55,"l",with(still,{root={82,540,0,0,-2.3,0},rs={20,0,62},ls={20,0,-62},rh={62,0,34},lh={96,0,-34},rk={-46,0,0},lk={-10,0,0},neck={-24,0,0}})),
	at(1.9,"l",with(still,{root={82,720,0,0,-2.3,0},rs={20,0,62},ls={20,0,-62},rh={96,0,34},lh={62,0,-34},rk={-10,0,0},lk={-46,0,0},neck={-24,0,0}}))}})
add("spin",{len=.95,full=true,sounds={{.2,"jump"}},keys={at(0,"s",still),
	at(.2,"o",with(still,{root={0,-38,0,0,0,0},waist={0,-24,0},rs={10,0,40},ls={10,0,-40},squat={.5}})),
	at(.66,"s",with(still,{root={0,350,0,0,1.3,0},rs={60,50,0},ls={60,-50,0},re={70,0,0},le={70,0,0},rh={4,0,2},lh={16,0,-2},lk={-34,0,0}})),
	at(.78,"i",with(still,{root={0,360,0,0,0,0},rs={20,0,44},ls={20,0,-44},squat={.55}})),
	at(.95,"s",with(still,{root={0,360,0,0,0,0}}))}})
add("victory",{len=1.5,full=true,sounds={{.2,"jump"},{.85,"jump"}},keys={at(0,"s",still),
	at(.18,"o",with(still,{squat={.6},rs={20,0,14},ls={20,0,-14},re={80,0,0},le={80,0,0},waist={-12,0,0}})),
	at(.42,"o",with(still,{root={4,0,0,0,1.7,0},rs={176,0,14},re={4,0,0},ls={30,0,-26},le={90,0,0},waist={8,-8,0},neck={14,0,0},rh={-10,0,4},rk={-50,0,0},lh={34,0,-4},lk={-66,0,0}})),
	at(.68,"i",with(still,{squat={.6},rs={150,0,16},re={40,0,0},ls={20,0,-20},le={86,0,0}})),
	at(.98,"o",with(still,{root={4,0,0,0,1.5,0},rs={168,0,18},re={4,0,0},ls={168,0,-18},le={4,0,0},waist={10,0,0},neck={16,0,0},rh={-14,0,10},rk={-60,0,0},lh={-14,0,-10},lk={-60,0,0}})),
	at(1.22,"i",with(still,{squat={.5},rs={120,0,26},ls={120,0,-26},re={30,0,0},le={30,0,0}})),
	at(1.5,"s",still)}})
add("kick",{len=.86,full=true,sounds={{.24,"slash"}},keys={at(0,"s",still),
	at(.2,"o",with(still,{root={0,-24,0,0,0,0},waist={0,-18,0},rs={50,20,0},re={96,0,0},ls={64,-20,0},le={100,0,0},rh={70,0,14},rk={-104,0,0},neck={0,30,0},squat={0}})),
	at(.34,"i",with(still,{root={16,46,10,0,.05,0},waist={10,26,-12},rs={-30,0,34},re={30,0,0},ls={52,-20,0},le={96,0,0},rh={104,0,26},rk={-4,0,0},lh={-14,0,0},neck={-6,-50,0}})),
	at(.48,"s",with(still,{root={14,58,10,0,.05,0},waist={10,30,-12},rs={-34,0,36},re={30,0,0},ls={52,-20,0},le={96,0,0},rh={96,0,20},rk={-20,0,0},lh={-14,0,0},neck={-6,-60,0}})),
	at(.86,"s",still)}})
local fists={rhand={.55,.95,-.95},lhand={-.55,.95,-1.15},root={0,-16,0,0,0,0},rh={-10,0,5},lh={14,0,-5},squat={.25},neck={2,14,0},waist={-4,0,0}}
add("punch",{len=1.5,full=true,sounds={{.18,"slash"},{.46,"slash"},{.86,"lunge"}},keys={at(0,"s",fists),
	at(.14,"o",with(fists,{waist={-4,-14,0}})),
	at(.24,"i",with(fists,{lhand={-.2,.7,-2.0},waist={-8,-26,0},root={-3,-18,0,0,0,-.2}})),
	at(.4,"s",fists),
	at(.52,"i",with(fists,{rhand={.15,.7,-2.05},waist={-8,34,0},root={-4,-4,0,0,0,-.25},neck={4,-20,0}})),
	at(.7,"s",with(fists,{squat={.55},waist={-14,-26,0}})),
	at(.9,"i",with(fists,{rhand={.1,1.7,-1.35},waist={8,36,0},root={2,6,0,0,.35,-.2},neck={2,-28,0},squat={0}})),
	at(1.12,"o",with(fists,{rhand={.1,1.8,-1.25},waist={9,38,0},root={2,6,0,0,.3,-.2},neck={2,-28,0},squat={0}})),
	at(1.5,"s",fists)}})
add("bow",{len=2.1,full=true,keys={at(0,"s",with(still,{rhand={1.05,-1.2,-.2}})),
	at(.5,"s",with(still,{rhand={.1,.0,-.75},ls={-16,0,-16},waist={-52,0,0},root={-6,0,0,0,0,.15},neck={-18,0,0},rh={-14,0,2},lh={14,0,-2}})),
	at(1.35,"s",with(still,{rhand={.1,.0,-.75},ls={-16,0,-16},waist={-55,0,0},root={-6,0,0,0,0,.15},neck={-20,0,0},rh={-14,0,2},lh={14,0,-2}})),
	at(2.1,"s",with(still,{rhand={1.05,-1.2,-.2}}))}})
add("salute",{len=1.9,keys={at(0,"s",{rhand={1.05,-1.2,-.2},ls={0,0,-3},neck={0,0,0},waist={0,0,0}}),
	at(.3,"o",{rhand={.62,1.72,-.62},ls={0,0,-3},neck={4,0,0},waist={4,0,0}}),
	at(1.4,"s",{rhand={.62,1.72,-.62},ls={0,0,-3},neck={4,0,0},waist={4,0,0}}),
	at(1.58,"o",{rhand={.95,1.5,-1.3},ls={0,0,-3},neck={2,0,0},waist={2,0,0}}),
	at(1.9,"s",{rhand={1.05,-1.2,-.2},ls={0,0,-3},neck={0,0,0},waist={0,0,0}})}})
add("clap",{len=.44,loop=true,keys={at(0,"s",{rhand={.14,.2,-1.2},lhand={-.14,.2,-1.2},waist={-4,0,0},neck={2,0,0}}),
	at(.2,"o",{rhand={.72,.34,-1.05},lhand={-.72,.34,-1.05},waist={-1,0,0},neck={6,0,0}}),
	at(.44,"i",{rhand={.14,.2,-1.2},lhand={-.14,.2,-1.2},waist={-4,0,0},neck={2,0,0}})}})
add("facepalm",{len=2.4,keys={at(0,"s",{rhand={1.05,-1.2,-.2},neck={0,0,0},waist={0,0,0}}),
	at(.34,"i",{rhand={.12,1.5,-.78},neck={-16,0,0},waist={-6,0,0}}),
	at(.8,"s",{rhand={.12,1.42,-.8},neck={-24,14,0},waist={-9,3,0}}),
	at(1.15,"s",{rhand={.12,1.42,-.8},neck={-24,-14,0},waist={-9,-3,0}}),
	at(1.5,"s",{rhand={.12,1.42,-.8},neck={-24,10,0},waist={-9,2,0}}),
	at(1.85,"s",{rhand={.12,1.42,-.8},neck={-22,0,0},waist={-8,0,0}}),
	at(2.4,"s",{rhand={1.05,-1.2,-.2},neck={0,0,0},waist={0,0,0}})}})
add("think",{len=3.6,loop=true,keys={at(0,"s",{rhand={.2,1.02,-.82},lhand={.35,-.05,-.8},neck={4,14,5},waist={0,4,0}}),
	at(1.0,"s",{rhand={.2,1.0,-.84},lhand={.35,-.05,-.8},neck={9,20,7},waist={2,6,0}}),
	at(2.2,"s",{rhand={.2,1.0,-.84},lhand={.35,-.05,-.8},neck={9,-12,-4},waist={2,-4,0}}),
	at(3.6,"s",{rhand={.2,1.02,-.82},lhand={.35,-.05,-.8},neck={4,14,5},waist={0,4,0}})}})
add("flex",{len=2.6,full=true,keys={at(0,"s",with(still,{rhand={1.1,-1.2,-.2},lhand={-1.1,-1.2,-.2}})),
	at(.35,"b",with(still,{rhand={1.7,1.5,-.12},lhand={-1.7,1.5,-.12},waist={7,0,0},neck={2,26,0},rh={0,0,10},lh={0,0,-10}})),
	at(.75,"s",with(still,{rhand={1.6,1.42,-.12},lhand={-1.6,1.42,-.12},waist={5,0,0},neck={2,30,0},rh={0,0,10},lh={0,0,-10}})),
	at(1.0,"b",with(still,{rhand={1.7,1.54,-.12},lhand={-1.7,1.54,-.12},waist={8,0,0},neck={2,-26,0},rh={0,0,10},lh={0,0,-10}})),
	at(1.4,"s",with(still,{rhand={1.6,1.42,-.12},lhand={-1.6,1.42,-.12},waist={5,0,0},neck={2,-30,0},rh={0,0,10},lh={0,0,-10}})),
	at(1.75,"b",with(still,{rhand={.35,-.35,-.95},lhand={-.35,-.35,-.95},waist={-22,14,0},neck={14,-10,0},rh={-8,0,8},lh={12,0,-8},squat={.2}})),
	at(2.2,"s",with(still,{rhand={.35,-.3,-.95},lhand={-.35,-.3,-.95},waist={-24,16,0},neck={16,-12,0},rh={-8,0,8},lh={12,0,-8},squat={.22}})),
	at(2.6,"s",with(still,{rhand={1.1,-1.2,-.2},lhand={-1.1,-1.2,-.2}}))}})
add("pushups",{len=1.6,from=.6,loop=true,full=true,low=true,keys={at(0,"s",with(still,{rhand={1.1,-1.2,-.2},lhand={-1.1,-1.2,-.2}})),
	at(.6,"s",with(still,{root={-74,0,0,0,-1.62,0},rhand={1.25,.35,-1.75},lhand={-1.25,.35,-1.75},rh={0,0,2},lh={0,0,-2},neck={24,0,0}})),
	at(1.05,"s",with(still,{root={-83,0,0,0,-2.32,0},rhand={1.4,.35,-.95},lhand={-1.4,.35,-.95},rh={0,0,2},lh={0,0,-2},neck={30,0,0}})),
	at(1.6,"s",with(still,{root={-74,0,0,0,-1.62,0},rhand={1.25,.35,-1.75},lhand={-1.25,.35,-1.75},rh={0,0,2},lh={0,0,-2},neck={24,0,0}}))}})
add("sit",{len=4,from=.4,loop=true,full=true,low=true,keys={at(0,"s",still),
	at(.4,"s",with(still,{root={8,0,0,0,-1.72,0},rh={86,0,9},lh={96,0,-9},rk={-14,0,0},lk={-44,0,0},rs={-34,0,16},ls={-34,0,-16},re={6,0,0},le={6,0,0},waist={0,0,0},neck={-6,0,0}})),
	at(2.2,"s",with(still,{root={10,0,0,0,-1.72,0},rh={86,0,9},lh={96,0,-9},rk={-14,0,0},lk={-44,0,0},rs={-36,0,16},ls={-36,0,-16},re={6,0,0},le={6,0,0},waist={2,0,0},neck={-2,0,4}})),
	at(4,"s",with(still,{root={8,0,0,0,-1.72,0},rh={86,0,9},lh={96,0,-9},rk={-14,0,0},lk={-44,0,0},rs={-34,0,16},ls={-34,0,-16},re={6,0,0},le={6,0,0},waist={0,0,0},neck={-6,0,0}}))}})
add("sleep",{len=4.6,from=.8,loop=true,full=true,low=true,zzz=true,keys={at(0,"s",with(still,{rhand={1.05,-1.2,-.2},lhand={-1.05,-1.2,-.2}})),
	at(.4,"s",with(still,{root={14,0,0,0,-1.72,0},rh={90,0,6},lh={90,0,-6},rk={-20,0,0},lk={-20,0,0},rhand={1.2,-.9,.7},lhand={-1.2,-.9,.7}})),
	at(.8,"s",with(still,{root={88,0,0,0,-2.42,0},rh={0,0,5},lh={34,0,-5},lk={-62,0,0},rhand={.55,1.75,.35},lhand={-.2,.05,-.72},neck={-6,16,0}})),
	at(2.7,"s",with(still,{root={88,0,0,0,-2.4,0},rh={0,0,5},lh={36,0,-7},lk={-64,0,0},rhand={.55,1.75,.35},lhand={-.2,.05,-.8},neck={-4,20,0},waist={-2,0,0}})),
	at(4.6,"s",with(still,{root={88,0,0,0,-2.42,0},rh={0,0,5},lh={34,0,-5},lk={-62,0,0},rhand={.55,1.75,.35},lhand={-.2,.05,-.72},neck={-6,16,0}}))}})
add("meditate",{len=4.4,from=.6,loop=true,full=true,low=true,keys={at(0,"s",with(still,{rhand={1.05,-1.2,-.2},lhand={-1.05,-1.2,-.2}})),
	at(.6,"s",with(still,{root={0,0,0,0,-.75,0},rh={76,0,38},lh={76,0,-38},rk={-118,0,0},lk={-118,0,0},rhand={1.25,-.62,-1.0},lhand={-1.25,-.62,-1.0},neck={-6,0,0}})),
	at(2.5,"s",with(still,{root={0,0,0,0,-.35,0},rh={76,0,38},lh={76,0,-38},rk={-118,0,0},lk={-118,0,0},rhand={1.25,-.62,-1.0},lhand={-1.25,-.62,-1.0},neck={-9,0,0},waist={2,0,0}})),
	at(4.4,"s",with(still,{root={0,0,0,0,-.75,0},rh={76,0,38},lh={76,0,-38},rk={-118,0,0},lk={-118,0,0},rhand={1.25,-.62,-1.0},lhand={-1.25,-.62,-1.0},neck={-6,0,0}}))}})
local guitar={lhand={-1.5,.85,-.75},rhand={.42,-.1,-.85},waist={8,14,0},root={2,10,0,0,0,0},rh={-6,0,12},lh={12,0,-12},squat={.25},neck={6,0,0}}
add("air guitar",{len=.8,loop=true,full=true,keys={at(0,"s",guitar),
	at(.1,"i",with(guitar,{rhand={.38,-.55,-.8},neck={-20,0,0},waist={0,14,0},squat={.38}})),
	at(.2,"o",guitar),
	at(.3,"i",with(guitar,{rhand={.38,-.55,-.8},neck={-20,0,0},waist={0,14,0},squat={.38}})),
	at(.4,"o",with(guitar,{lhand={-1.3,.7,-.8}})),
	at(.5,"i",with(guitar,{rhand={.38,-.55,-.8},lhand={-1.3,.7,-.8},neck={-20,0,0},waist={0,14,0},squat={.38}})),
	at(.6,"o",with(guitar,{lhand={-1.3,.7,-.8}})),
	at(.7,"i",with(guitar,{rhand={.38,-.55,-.8},neck={-20,0,0},waist={0,14,0},squat={.38}})),
	at(.8,"o",guitar)}})
add("headbang",{len=.44,loop=true,full=true,keys={at(0,"s",with(still,{waist={4,0,0},neck={14,0,0},rs={28,0,12},ls={28,0,-12},re={80,0,0},le={80,0,0},rh={-6,0,9},lh={8,0,-9},squat={.12}})),
	at(.2,"i",with(still,{waist={-26,0,0},neck={-34,0,0},rs={18,0,14},ls={18,0,-14},re={84,0,0},le={84,0,0},rh={-6,0,9},lh={8,0,-9},squat={.34}})),
	at(.44,"o",with(still,{waist={4,0,0},neck={14,0,0},rs={28,0,12},ls={28,0,-12},re={80,0,0},le={80,0,0},rh={-6,0,9},lh={8,0,-9},squat={.12}}))}})
local function floss(side,front) return with(still,{root={0,0,-5*side,.26*side,0,0},rh={0,0,5*side+3},lh={0,0,5*side-3},waist={0,0,9*side},re={4,0,0},le={4,0,0},
	rs=side>0 and {front*26,0,-30} or {front*-26,0,52},ls=side>0 and {front*-26,0,-52} or {front*26,0,30},neck={0,0,-3*side}}) end
add("floss",{len=1.44,loop=true,full=true,keys={at(0,"s",floss(1,1)),at(.18,"s",floss(-1,1)),at(.36,"s",floss(1,-1)),at(.54,"s",floss(-1,-1)),at(.72,"s",floss(1,1)),at(.9,"s",floss(-1,-1)),at(1.08,"s",floss(1,-1)),at(1.26,"s",floss(-1,1)),at(1.44,"s",floss(1,1))}})
local machine={with(still,{rs={90,0,0},re={0,0,0},ls={0,0,-6},le={90,0,0},neck={0,-34,0}}),with(still,{rs={0,0,90},re={0,0,0},ls={90,0,0},le={90,0,0},neck={0,34,0},waist={0,22,0}}),
	with(still,{rs={90,0,90},re={90,0,0},ls={90,0,-90},le={90,0,0},neck={-16,0,0},waist={0,-22,0}}),with(still,{rs={0,0,8},re={90,0,0},ls={90,0,0},le={0,0,0},neck={0,0,16},waist={-20,0,0}})}
do
	local keys={}
	for index=0,4 do local pose=machine[index%4+1] keys[#keys+1]=at(index*.5,"o",pose) if index<4 then keys[#keys+1]=at(index*.5+.34,"l",pose) end end
	add("robot",{len=2,loop=true,full=true,keys=keys})
end
add("shrug",{len=1.5,keys={at(0,"s",{rhand={1.1,-1.1,-.3},lhand={-1.1,-1.1,-.3},neck={0,0,0},waist={0,0,0}}),
	at(.3,"b",{rhand={1.75,.22,-.95},lhand={-1.75,.22,-.95},neck={2,0,13},waist={3,0,0}}),
	at(1.0,"s",{rhand={1.7,.14,-.95},lhand={-1.7,.14,-.95},neck={2,0,15},waist={3,0,0}}),
	at(1.5,"s",{rhand={1.1,-1.1,-.3},lhand={-1.1,-1.1,-.3},neck={0,0,0},waist={0,0,0}})}})
add("nod",{len=.95,keys={at(0,"s",{neck={0,0,0}}),at(.17,"s",{neck={-22,0,0}}),at(.36,"s",{neck={7,0,0}}),at(.54,"s",{neck={-18,0,0}}),at(.73,"s",{neck={4,0,0}}),at(.95,"s",{neck={0,0,0}})}})
add("no",{len=1.15,keys={at(0,"s",{neck={0,0,0}}),at(.17,"s",{neck={-2,34,0}}),at(.4,"s",{neck={-2,-34,0}}),at(.62,"s",{neck={-2,28,0}}),at(.84,"s",{neck={-2,-22,0}}),at(1.15,"s",{neck={0,0,0}})}})
add("talk",{len=2.8,loop=true,keys={at(0,"s",{rhand={.95,-.15,-1.1},lhand={-1.1,-.75,-.6},neck={0,0,0},waist={0,0,0}}),
	at(.45,"s",{rhand={1.35,.2,-1.15},lhand={-1.1,-.7,-.65},neck={5,-5,0},waist={0,-5,0}}),
	at(.9,"s",{rhand={.85,.0,-1.15},lhand={-1.0,-.35,-.95},neck={-4,0,3},waist={-2,0,0}}),
	at(1.45,"s",{rhand={.95,-.45,-.95},lhand={-1.4,.15,-1.1},neck={4,7,-3},waist={0,6,0}}),
	at(2.05,"s",{rhand={1.05,.1,-1.15},lhand={-1.05,.05,-1.15},neck={-5,0,0},waist={-3,0,0}}),
	at(2.8,"s",{rhand={.95,-.15,-1.1},lhand={-1.1,-.75,-.6},neck={0,0,0},waist={0,0,0}})}})
local undead={rs={84,6,0},ls={92,-6,0},re={6,0,0},le={-0,0,0},waist={-12,0,0},neck={8,0,16},root={0,0,6,0,0,0},rh={14,0,2},lh={-12,0,-2},lk={-10,0,0},squat={.12}}
add("zombie",{len=1.8,loop=true,full=true,keys={at(0,"s",undead),
	at(.9,"s",with(undead,{rs={94,6,0},ls={82,-6,0},root={0,0,-6,0,0,0},neck={8,0,-14},rh={-12,0,2},rk={-10,0,0},lh={14,0,-2},lk={0,0,0},waist={-15,8,0}})),
	at(1.8,"s",undead)}})
add("jumping jacks",{len=.84,loop=true,full=true,keys={at(0,"s",with(still,{squat={.22}})),
	at(.2,"o",with(still,{root={0,0,0,0,.7,0},rs={0,0,95},ls={0,0,-95},re={0,0,0},le={0,0,0},rh={0,0,14},lh={0,0,-14}})),
	at(.42,"i",with(still,{root={0,0,0,0,-.12,0},rs={0,0,166},ls={0,0,-166},re={0,0,0},le={0,0,0},rh={0,0,24},lh={0,0,-24}})),
	at(.62,"o",with(still,{root={0,0,0,0,.7,0},rs={0,0,95},ls={0,0,-95},re={0,0,0},le={0,0,0},rh={0,0,14},lh={0,0,-14}})),
	at(.84,"i",with(still,{squat={.22}}))}})
add("stretch",{len=3,keys={at(0,"s",{rhand={1.05,-1.1,-.3},lhand={-1.05,-1.1,-.3},waist={0,0,0},neck={0,0,0}}),
	at(.6,"s",{rhand={.22,2.45,-.1},lhand={-.22,2.45,-.1},waist={8,0,0},neck={12,0,0}}),
	at(1.2,"s",{rhand={.3,2.45,-.1},lhand={-.1,2.45,-.1},waist={4,0,-20},neck={4,0,-8}}),
	at(1.9,"s",{rhand={.1,2.45,-.1},lhand={-.3,2.45,-.1},waist={4,0,20},neck={4,0,8}}),
	at(2.4,"s",{rhand={1.3,1.1,-.1},lhand={-1.3,1.1,-.1},waist={0,0,0},neck={0,0,0}}),
	at(3,"s",{rhand={1.05,-1.1,-.3},lhand={-1.05,-1.1,-.3},waist={0,0,0},neck={0,0,0}})}})
add("look around",{len=3.4,keys={at(0,"s",{neck={0,0,0},waist={0,0,0}}),at(.5,"s",{neck={3,48,0},waist={0,14,0}}),at(1.3,"s",{neck={5,54,0},waist={0,16,0}}),at(1.9,"s",{neck={2,-48,0},waist={0,-14,0}}),at(2.8,"s",{neck={7,-54,0},waist={0,-16,0}}),at(3.4,"s",{neck={0,0,0},waist={0,0,0}})}})
local grid={rs={-28,0,8},ls={-28,0,-8},re={20,0,0},le={20,0,0},waist={-10,0,0},neck={8,0,0}}
add("griddy",{len=1.2,loop=true,full=true,keys={
	at(0,"s",with(grid,{root={0,0,0,0,.0,0},rh={34,0,6},rk={-6,0,0},ra={22,0,0},lh={-6,0,-3},lk={-24,0,0}})),
	at(.15,"o",with(grid,{root={0,0,0,0,.3,0},rs={44,0,8},ls={44,0,-8},re={46,0,0},le={46,0,0},rh={6,0,3},rk={-30,0,0},lh={6,0,-3},lk={-30,0,0}})),
	at(.3,"i",with(grid,{root={0,0,0,0,0,0},lh={34,0,-6},lk={-6,0,0},la={22,0,0},rh={-6,0,3},rk={-24,0,0}})),
	at(.45,"o",with(grid,{root={0,0,0,0,.3,0},rs={44,0,8},ls={44,0,-8},re={46,0,0},le={46,0,0},rh={6,0,3},rk={-30,0,0},lh={6,0,-3},lk={-30,0,0}})),
	at(.6,"i",with(grid,{root={0,0,0,0,0,0},rh={34,0,6},rk={-6,0,0},ra={22,0,0},lh={-6,0,-3},lk={-24,0,0},rs={112,34,0},ls={112,-34,0},re={92,0,0},le={92,0,0},neck={12,0,0}})),
	at(.75,"o",with(grid,{root={0,0,0,0,.3,0},rs={112,34,0},ls={112,-34,0},re={92,0,0},le={92,0,0},rh={6,0,3},rk={-30,0,0},lh={6,0,-3},lk={-30,0,0},neck={12,0,0}})),
	at(.9,"i",with(grid,{root={0,0,0,0,0,0},lh={34,0,-6},lk={-6,0,0},la={22,0,0},rh={-6,0,3},rk={-24,0,0}})),
	at(1.05,"o",with(grid,{root={0,0,0,0,.3,0},rs={44,0,8},ls={44,0,-8},re={46,0,0},le={46,0,0},rh={6,0,3},rk={-30,0,0},lh={6,0,-3},lk={-30,0,0}})),
	at(1.2,"i",with(grid,{root={0,0,0,0,.0,0},rh={34,0,6},rk={-6,0,0},ra={22,0,0},lh={-6,0,-3},lk={-24,0,0}}))}})
add("take the l",{len=.72,loop=true,full=true,keys={
	at(0,"i",with(still,{rhand={.3,1.95,-.62},ls={10,0,-26},le={60,0,0},root={0,0,6,-.15,0,0},rh={0,0,42},rk={-6,0,0},lh={0,0,-8},squat={0},neck={4,0,6}})),
	at(.18,"o",with(still,{rhand={.3,1.95,-.62},ls={10,0,-16},le={60,0,0},root={0,0,0,0,.42,0},rh={0,0,12},rk={-26,0,0},lh={0,0,-12},lk={-26,0,0},neck={8,0,0}})),
	at(.36,"i",with(still,{rhand={.3,1.95,-.62},ls={10,0,-26},le={60,0,0},root={0,0,-6,.15,0,0},lh={0,0,-42},lk={-6,0,0},rh={0,0,8},neck={4,0,-6}})),
	at(.54,"o",with(still,{rhand={.3,1.95,-.62},ls={10,0,-16},le={60,0,0},root={0,0,0,0,.42,0},rh={0,0,12},rk={-26,0,0},lh={0,0,-12},lk={-26,0,0},neck={8,0,0}})),
	at(.72,"i",with(still,{rhand={.3,1.95,-.62},ls={10,0,-26},le={60,0,0},root={0,0,6,-.15,0,0},rh={0,0,42},rk={-6,0,0},lh={0,0,-8},squat={0},neck={4,0,6}}))}})
add("dab",{len=1.3,full=true,keys={at(0,"s",with(still,{rhand={1.05,-1.1,-.3}})),
	at(.2,"o",with(still,{rhand={.95,-.2,-.9},ls={20,0,-20},waist={-6,-10,0},squat={.3}})),
	at(.34,"b",with(still,{rhand={-.75,1.75,-.75},ls={-6,0,-122},le={0,0,0},waist={-10,18,14},neck={-34,26,0},rh={0,0,14},lh={8,0,-10},squat={.12}})),
	at(.95,"s",with(still,{rhand={-.75,1.75,-.75},ls={-6,0,-122},le={0,0,0},waist={-10,18,14},neck={-34,26,0},rh={0,0,14},lh={8,0,-10},squat={.14}})),
	at(1.3,"s",with(still,{rhand={1.05,-1.1,-.3}}))}})
add("moonwalk",{len=3.2,full=true,step={.2,3.0,-9},keys=(function()
	local keys={at(0,"s",still)}
	for index=0,7 do
		local right=index%2==0
		local a,b=right and "r" or "l",right and "l" or "r"
		keys[#keys+1]=at(.2+index*.35,"s",with(still,{waist={-8,0,0},neck={6,0,0},root={0,0,0,0,-.05,0},rs={right and 22 or -22,0,6},ls={right and -22 or 22,0,-6},re={40,0,0},le={40,0,0},[a.."h"]={26,0,a=="r" and 2 or -2},[a.."k"]={-4,0,0},[b.."h"]={-10,0,b=="r" and 2 or -2},[b.."k"]={-42,0,0},[b.."a"]={-22,0,0}}))
	end
	keys[#keys+1]=at(3.2,"s",still)
	return keys
end)()})
add("t-pose",{len=2.4,loop=true,full=true,keys={at(0,"s",with(still,{rs={0,0,90},ls={0,0,-90},re={0,0,0},le={0,0,0},rh={0,0,0},lh={0,0,0}})),at(1.2,"s",with(still,{rs={0,0,90},ls={0,0,-90},re={0,0,0},le={0,0,0},rh={0,0,0},lh={0,0,0},root={0,0,0,0,.35,0}})),at(2.4,"s",with(still,{rs={0,0,90},ls={0,0,-90},re={0,0,0},le={0,0,0},rh={0,0,0},lh={0,0,0}}))}})


-- ---------- newer moves
-- More with the sword.
add("cross slash",{len=.98,full=true,sword=true,swing={.14,.72},sounds={{.13,"slash"},{.48,"slash"}},effects={{.34,"arc",45},{.68,"arc",-45}},step={.14,.72,3},keys={
	at(0,"s",guard),
	at(.15,"o",with(guard,{rs={150,-10,30},re={52,0,0},sword={-24,0,-30},waist={10,-36,6},root={3,-16,0,0,0,.1},ls={52,-18,-12},neck={0,36,0},squat={.1}})),
	at(.29,"i",with(guard,{rs={54,40,0},re={6,0,0},sword={-74,0,-40},waist={-18,34,-6},root={-8,14,0,0,0,-.25},ls={-26,0,-40},neck={8,-34,0},rh={-30,0,6},lh={36,0,-4},squat={.44}})),
	at(.44,"o",with(guard,{rs={38,58,0},re={34,0,0},sword={-44,0,110},waist={-20,44,-4},root={-6,18,0,0,0,-.25},ls={-20,0,-40},neck={8,-44,0},rh={-30,0,6},lh={36,0,-4},squat={.5}})),
	at(.62,"i",with(guard,{rs={128,-22,30},re={4,0,0},sword={-80,0,140},waist={8,-32,8},root={2,-16,0,0,.1,-.3},ls={36,-10,-26},neck={-2,34,0},rh={28,0,6},lh={-26,0,-4},squat={.16}})),
	at(.76,"o",with(guard,{rs={146,-28,38},re={8,0,0},sword={-72,0,150},waist={10,-40,8},root={3,-20,0,0,.05,-.3},ls={42,-10,-26},neck={-2,42,0},rh={28,0,6},lh={-26,0,-4},squat={.2}})),
	at(.98,"s",guard)}})
add("heavy slash",{len=1.34,full=true,sword=true,swing={.56,.8},stop={{.7,.09}},sounds={{.5,"heavy"},{.7,"slam"}},effects={{.7,"rocks",4.4},{.7,"sparks",4.6}},step={.5,.72,3.4},keys={
	at(0,"s",guard),
	at(.34,"o",with(guard,{rs={160,-34,26},re={74,0,0},ls={150,-44,-6},le={82,0,0},sword={34,0,-10},waist={18,-52,8},root={8,-30,0,0,0,.35},neck={2,66,0},rh={10,0,10},lh={-18,0,-6},squat={.3}})),
	at(.5,"s",with(guard,{rs={166,-36,26},re={80,0,0},ls={154,-46,-6},le={86,0,0},sword={42,0,-10},waist={20,-56,8},root={9,-32,0,0,.05,.4},neck={2,70,0},rh={10,0,10},lh={-20,0,-6},squat={.34}})),
	at(.7,"i",with(guard,{rs={84,26,0},re={6,0,0},ls={88,-28,0},le={14,0,0},sword={-70,0,-22},waist={-40,26,-6},root={-14,12,0,0,0,-.45},neck={26,-24,0},rh={-38,0,8},lh={56,0,-6},squat={.8}})),
	at(1.0,"o",with(guard,{rs={82,26,0},re={8,0,0},ls={86,-28,0},le={16,0,0},sword={-70,0,-22},waist={-44,28,-6},root={-14,13,0,0,0,-.45},neck={28,-26,0},rh={-38,0,8},lh={56,0,-6},squat={.86}})),
	at(1.34,"s",guard)}})
add("whirlwind",{len=1.72,full=true,sword=true,swing={.24,1.4},sounds={{.22,"slash"},{.56,"slash"},{.9,"slash"},{1.2,"heavy"}},effects={{.4,"wind"},{.75,"wind"},{1.1,"wind"}},step={.3,1.3,5},keys={
	at(0,"s",guard),
	at(.24,"o",with(guard,{rs={76,-20,64},re={10,0,0},sword={-80,0,-90},waist={-6,-36,0},root={0,-52,0,0,0,0},ls={40,0,-50},squat={.6},neck={0,40,0}})),
	at(.58,"l",with(guard,{rs={84,0,78},re={2,0,0},sword={-86,0,-90},waist={-4,10,0},root={-6,320,4,0,.1,0},ls={60,0,-74},le={10,0,0},rh={-8,0,12},lh={30,0,-10},lk={-48,0,0},neck={0,20,0},squat={.2}})),
	at(.92,"l",with(guard,{rs={96,0,84},re={2,0,0},sword={-86,0,-90},waist={2,10,0},root={4,680,-4,0,.7,0},ls={80,0,-86},le={6,0,0},rh={18,0,12},rk={-60,0,0},lh={-6,0,-10},lk={-30,0,0},neck={0,20,0},squat={0}})),
	at(1.26,"l",with(guard,{rs={80,10,70},re={2,0,0},sword={-86,0,-90},waist={-10,16,0},root={-6,1040,0,0,.1,0},ls={40,0,-60},le={14,0,0},rh={-16,0,12},lh={28,0,-10},neck={2,10,0},squat={.45}})),
	at(1.44,"o",with(guard,{rs={70,44,20},re={10,0,0},sword={-78,0,-80},waist={-16,34,0},root={-6,1086,0,0,0,0},ls={-16,0,-46},neck={8,-28,0},rh={-30,0,8},lh={34,0,-6},squat={.72}})),
	at(1.72,"s",with(guard,{root={0,1066,0,0,0,0}}))}})
add("iaido",{len=1.9,full=true,sword=true,swing={.72,.92},trail={.7,.95},stop={{.9,.1}},sounds={{.1,"sheath"},{.7,"unsheath"},{.74,"heavy"}},effects={{.84,"arc",8,1.5},{1.16,"sparks",9,1.2}},step={.72,.86,15},keys={
	at(0,"s",guard),
	at(.34,"o",with(guard,{rhand={-.55,-.35,-.8},ls={26,-10,-12},le={46,0,0},sword={-18,-62,0},waist={-20,26,0},root={-4,18,0,0,0,.1},neck={16,-40,0},rh={-6,0,8},lh={18,0,-8},squat={.7}})),
	at(.7,"s",with(guard,{rhand={-.6,-.38,-.78},ls={28,-10,-12},le={48,0,0},sword={-18,-66,0},waist={-26,32,0},root={-6,22,0,0,0,.15},neck={20,-48,0},rh={-10,0,8},lh={22,0,-8},squat={.86}})),
	at(.84,"i",with(guard,{rhand={1.75,.7,-1.15},ls={-34,0,-44},le={12,0,0},sword={-84,-30,90},waist={-16,-44,0},root={-14,-20,0,0,0,-.5},neck={18,54,0},rh={-46,0,6},lh={54,0,-6},squat={.66}})),
	at(1.3,"o",with(guard,{rhand={1.9,.62,-.8},ls={-38,0,-46},le={12,0,0},sword={-84,-44,90},waist={-16,-52,0},root={-14,-24,0,0,0,-.5},neck={18,62,0},rh={-46,0,6},lh={54,0,-6},squat={.72}})),
	at(1.9,"s",with(guard,{rhand={1.0,-.1,-1.0}}))}})
add("triple thrust",{len=1.12,full=true,sword=true,swing={.14,.86},sounds={{.14,"lunge"},{.4,"lunge"},{.66,"heavy"}},step={.12,.8,5},keys=(function()
	local back=with(guard,{rs={-20,0,14},re={110,0,0},sword={-84,0,0},waist={-2,-34,0},root={0,-16,0,0,0,.15},ls={66,-8,-8},le={20,0,0},neck={2,46,0},rh={-14,0,6},lh={20,0,-4},squat={.3}})
	local function out(up,deep) return with(guard,{rs={88+up,4,2},re={2,0,0},sword={-88,0,0},waist={-8,34,0},root={-10,14,0,0,0,-.3-deep},ls={-26,0,-30},neck={10,-42,0},rh={-34-deep*20,0,6},lh={42+deep*20,0,-4},squat={.42+deep*.3}}) end
	return {at(0,"s",guard),at(.14,"o",back),at(.22,"i",out(0,0)),at(.38,"s",back),at(.47,"i",out(18,0)),at(.64,"s",back),at(.75,"i",out(-10,.5)),at(.9,"o",out(-10,.52)),at(1.12,"s",guard)}
end)()})
add("sword wave",{len=1.16,full=true,sword=true,swing={.42,.66},sounds={{.1,"charge"},{.44,"heavy"}},effects={{.1,"gather"},{.52,"wave"}},keys={
	at(0,"s",guard),
	at(.24,"o",with(guard,{rs={92,64,0},re={64,0,0},sword={-40,0,80},waist={-4,50,0},root={2,24,0,0,0,.2},ls={6,0,-26},neck={4,-66,0},rh={-8,0,8},lh={18,0,-8},squat={.46}})),
	at(.42,"s",with(guard,{rs={94,68,0},re={70,0,0},sword={-36,0,80},waist={-4,54,0},root={2,26,0,0,0,.22},ls={6,0,-26},neck={4,-70,0},rh={-8,0,8},lh={20,0,-8},squat={.54}})),
	at(.56,"i",with(guard,{rs={90,-30,40},re={2,0,0},sword={-86,0,90},waist={-10,-42,0},root={-8,-20,0,0,0,-.3},ls={-34,0,-44},neck={8,52,0},rh={-34,0,8},lh={40,0,-6},squat={.4}})),
	at(.82,"o",with(guard,{rs={84,-40,56},re={6,0,0},sword={-86,0,90},waist={-10,-50,0},root={-8,-24,0,0,0,-.3},ls={-36,0,-46},neck={8,62,0},rh={-34,0,8},lh={40,0,-6},squat={.44}})),
	at(1.16,"s",guard)}})

-- Dances and emotes.
local function jog(a,b,up) return with(still,{root={-4,0,0,0,up and .22 or 0,0},waist={-6,a=="r" and 12 or -12,0},neck={6,a=="r" and -8 or 8,0},
	[a.."h"]={up and 46 or 66,0,a=="r" and 3 or -3},[a.."k"]={-88,0,0},[b.."h"]={up and -12 or -30,0,b=="r" and 3 or -3},[b.."k"]={up and -8 or -22,0,0},[b.."a"]={-16,0,0},
	[a.."s"]={-34,0,a=="r" and 10 or -10},[a.."e"]={86,0,0},[b.."s"]={58,0,b=="r" and 8 or -8},[b.."e"]={92,0,0}}) end
add("running man",{len=.84,loop=true,full=true,keys={at(0,"s",jog("r","l")),at(.21,"s",jog("r","l",true)),at(.42,"s",jog("l","r")),at(.63,"s",jog("l","r",true)),at(.84,"s",jog("r","l"))}})
local hip={-1.05,-.5,-.42}
add("disco",{len=1.76,loop=true,full=true,keys={
	at(0,"o",with(still,{rhand={1.45,2.25,-.5},lhand=hip,waist={4,-20,-8},root={0,0,-5,.16,0,0},rh={0,0,10},lh={10,0,-16},lk={-24,0,0},neck={12,-28,0},squat={.05}})),
	at(.3,"s",with(still,{rhand={1.4,2.2,-.5},lhand=hip,waist={4,-22,-9},root={0,0,-6,.18,0,0},rh={0,0,10},lh={10,0,-16},lk={-26,0,0},neck={12,-30,0},squat={.07}})),
	at(.44,"o",with(still,{rhand={-.55,-.75,-1.05},lhand=hip,waist={-12,24,6},root={0,0,5,-.16,0,0},rh={10,0,16},rk={-24,0,0},lh={0,0,-10},neck={-4,26,0},squat={.2}})),
	at(.74,"s",with(still,{rhand={-.58,-.8,-1.05},lhand=hip,waist={-12,26,7},root={0,0,6,-.18,0,0},rh={10,0,16},rk={-26,0,0},lh={0,0,-10},neck={-4,28,0},squat={.22}})),
	at(.88,"o",with(still,{rhand={1.45,2.25,-.5},lhand=hip,waist={4,-20,-8},root={0,0,-5,.16,0,0},rh={0,0,10},lh={10,0,-16},lk={-24,0,0},neck={12,-28,0},squat={.05}})),
	at(1.18,"s",with(still,{rhand={1.4,2.2,-.5},lhand=hip,waist={4,-22,-9},root={0,0,-6,.18,0,0},rh={0,0,10},lh={10,0,-16},lk={-26,0,0},neck={12,-30,0},squat={.07}})),
	at(1.32,"o",with(still,{rhand={-.55,-.75,-1.05},lhand=hip,waist={-12,24,6},root={0,0,5,-.16,0,0},rh={10,0,16},rk={-24,0,0},lh={0,0,-10},neck={-4,26,0},squat={.2}})),
	at(1.62,"s",with(still,{rhand={-.58,-.8,-1.05},lhand=hip,waist={-12,26,7},root={0,0,6,-.18,0,0},rh={10,0,16},rk={-26,0,0},lh={0,0,-10},neck={-4,28,0},squat={.22}})),
	at(1.76,"o",with(still,{rhand={1.45,2.25,-.5},lhand=hip,waist={4,-20,-8},root={0,0,-5,.16,0,0},rh={0,0,10},lh={10,0,-16},lk={-24,0,0},neck={12,-28,0},squat={.05}}))}})
local function twist(s,low) return with(still,{root={-4,26*s,0,0,0,0},waist={-8,-46*s,0},neck={6,20*s,0},rs={34+22*s,0,16},ls={34-22*s,0,-16},re={88,0,0},le={88,0,0},rh={10,0,8},lh={10,0,-8},rk={-10,0,0},lk={-10,0,0},squat={low}}) end
add("twist",{len=1.92,loop=true,full=true,keys={at(0,"s",twist(1,.2)),at(.24,"s",twist(-1,.36)),at(.48,"s",twist(1,.56)),at(.72,"s",twist(-1,.74)),at(.96,"s",twist(1,.84)),at(1.2,"s",twist(-1,.7)),at(1.44,"s",twist(1,.5)),at(1.68,"s",twist(-1,.3)),at(1.92,"s",twist(1,.2))}})
add("chicken dance",{len=4.48,loop=true,full=true,keys=(function()
	local keys={} local t=0
	local function put(pose) keys[#keys+1]=at(t,"s",with(still,pose)) t+=.14 end
	for index=1,8 do local o=index%2 put({rs={62,-12,10+o*8},ls={62,12,-10-o*8},re={104-o*22,0,0},le={104-o*22,0,0},squat={.1+o*.1},neck={4-o*8,0,0}}) end
	for index=1,8 do local o=index%2 put({rs={6,0,28+o*46},ls={6,0,-28-o*46},re={128,0,0},le={128,0,0},waist={-8,0,0},squat={.16+o*.1},neck={2,0,0}}) end
	for index=1,8 do local o=index%2==0 and 1 or -1 put({rs={12,0,34},ls={12,0,-34},re={110,0,0},le={110,0,0},root={0,20*o,0,.06*o,0,0},waist={-14,-24*o,0},squat={.2+index*.08},neck={10,8*o,0}}) end
	for index=1,8 do local o=index%2 put({rs={74,24-o*18,0},ls={74,-24+o*18,0},re={34,0,0},le={34,0,0},waist={2,0,0},squat={.1},neck={6,0,0}}) end
	keys[#keys+1]=at(t,"s",with(still,{rs={62,-12,18},ls={62,12,-18},re={82,0,0},le={82,0,0},squat={.2},neck={-4,0,0}}))
	return keys
end)()})
add("sprinkler",{len=2.5,loop=true,full=true,keys=(function()
	local function pose(yaw,dip) return with(still,{rs={88,0,6},re={2,0,0},ls={138,34,-22},le={138,0,0},root={0,yaw,0,0,0,0},waist={0,yaw*.35,0},rh={0,0,9},lh={0,0,-9},squat={.14+dip},neck={4,-yaw*.2,0}}) end
	local keys={at(0,"s",pose(-54,0))}
	for index=1,7 do local t=.1+(index-1)*.26 keys[#keys+1]=at(t+.1,"o",pose(-54+index*15.5,.1)) keys[#keys+1]=at(t+.24,"s",pose(-54+index*15.5,0)) end
	keys[#keys+1]=at(2.5,"s",pose(-54,0))
	return keys
end)()})
add("worm",{len=1.5,from=.6,loop=true,full=true,low=true,step={.6,1.5,2.6},keys={at(0,"s",still),
	at(.34,"s",with(still,{root={-50,0,0,0,-1.5,-.3},rs={120,0,14},ls={120,0,-14},re={20,0,0},le={20,0,0},rh={10,0,3},lh={10,0,-3},rk={-50,0,0},lk={-50,0,0},waist={10,0,0}})),
	at(.6,"s",with(still,{root={-84,0,0,0,-2.3,0},waist={26,0,0},neck={26,0,0},rs={66,0,24},ls={66,0,-24},re={70,0,0},le={70,0,0},rh={18,0,4},lh={18,0,-4},rk={-34,0,0},lk={-34,0,0}})),
	at(.82,"s",with(still,{root={-96,0,0,0,-2.2,0},waist={-4,0,0},neck={34,0,0},rs={84,0,24},ls={84,0,-24},re={54,0,0},le={54,0,0},rh={-26,0,4},lh={-26,0,-4},rk={-66,0,0},lk={-66,0,0}})),
	at(1.05,"s",with(still,{root={-104,0,0,0,-1.95,0},waist={-30,0,0},neck={40,0,0},rs={112,0,24},ls={112,0,-24},re={30,0,0},le={30,0,0},rh={-16,0,4},lh={-16,0,-4},rk={-22,0,0},lk={-22,0,0}})),
	at(1.28,"s",with(still,{root={-88,0,0,0,-2.1,0},waist={-14,0,0},neck={34,0,0},rs={96,0,24},ls={96,0,-24},re={44,0,0},le={44,0,0},rh={22,0,4},lh={22,0,-4},rk={-8,0,0},lk={-8,0,0}})),
	at(1.5,"s",with(still,{root={-84,0,0,0,-2.3,0},waist={26,0,0},neck={26,0,0},rs={66,0,24},ls={66,0,-24},re={70,0,0},le={70,0,0},rh={18,0,4},lh={18,0,-4},rk={-34,0,0},lk={-34,0,0}}))}})
add("hype",{len=.92,loop=true,full=true,keys={
	at(0,"i",with(still,{squat={.5},waist={-16,-8,0},rs={120,0,10},re={70,0,0},ls={30,0,-14},le={90,0,0},neck={8,6,0}})),
	at(.23,"o",with(still,{root={3,0,0,0,.75,0},waist={6,8,0},rs={174,0,10},re={4,0,0},ls={10,0,-22},le={96,0,0},rh={6,0,5},rk={-34,0,0},lh={-10,0,-5},lk={-40,0,0},neck={10,-6,0}})),
	at(.46,"i",with(still,{squat={.5},waist={-16,8,0},ls={120,0,-10},le={70,0,0},rs={30,0,14},re={90,0,0},neck={8,-6,0}})),
	at(.69,"o",with(still,{root={3,0,0,0,.75,0},waist={6,-8,0},ls={174,0,-10},le={4,0,0},rs={10,0,22},re={96,0,0},lh={6,0,-5},lk={-34,0,0},rh={-10,0,5},rk={-40,0,0},neck={10,6,0}})),
	at(.92,"i",with(still,{squat={.5},waist={-16,-8,0},rs={120,0,10},re={70,0,0},ls={30,0,-14},le={90,0,0},neck={8,6,0}}))}})
add("macarena",{len=5.28,loop=true,full=true,keys=(function()
	local beats={{.9,.55,-1.9,-1.05,-1.1,-.3},{.9,.55,-1.9,-.9,.55,-1.9},{-.75,.7,-.72,-.9,.55,-1.9},{-.75,.7,-.72,.75,.62,-.84},{.55,1.75,.12,.75,.62,-.84},{.55,1.75,.12,-.55,1.75,.12},{-.55,-.45,-.74,-.55,1.75,.12},{-.55,-.45,-.74,.55,-.5,-.84},{1.02,-.5,-.3,.55,-.5,-.84},{1.02,-.5,-.3,-1.02,-.5,-.3}}
	local keys={at(0,"s",with(still,{rhand={1.02,-.9,-.3},lhand={-1.02,-.9,-.3},squat={.05}}))}
	for index,b in ipairs(beats) do
		local s=index%2==0 and 1 or -1
		local pose={rhand={b[1],b[2],b[3]},lhand={b[4],b[5],b[6]},root={0,0,2.5*s,.08*s,0,0},waist={0,0,-3*s},rh={0,0,6},lh={0,0,-6},neck={2,0,3*s},squat={.06}}
		keys[#keys+1]=at(index*.4-.14,"o",with(still,with(pose,{squat={.16}}))) keys[#keys+1]=at(index*.4,"s",with(still,pose))
	end
	for index=1,3 do local s=index%2==0 and 1 or -1 keys[#keys+1]=at(4+index*.24,"s",with(still,{rhand={1.02,-.5,-.3},lhand={-1.02,-.5,-.3},root={0,18*s,5*s,.2*s,0,0},waist={0,-14*s,-8*s},rh={0,0,8},lh={0,0,-8},squat={.3}})) end
	keys[#keys+1]=at(5.0,"o",with(still,{rhand={1.2,1.0,-.9},lhand={-1.2,1.0,-.9},root={0,0,0,0,.8,0},rh={20,0,6},lh={20,0,-6},rk={-60,0,0},lk={-60,0,0}}))
	keys[#keys+1]=at(5.28,"i",with(still,{rhand={1.02,-.9,-.3},lhand={-1.02,-.9,-.3},squat={.3}}))
	return keys
end)()})
add("gangnam",{len=3.52,loop=true,full=true,keys=(function()
	local keys={}
	for index=0,16 do
		local right=index%2==0 local up=index%2==1
		local lasso=index>=8 and index<16
		local a=index*math.pi/2
		keys[#keys+1]=at(index*.22,up and "o" or "i",with(still,{rhand=lasso and {.9+.42*math.cos(a),2.2,-.15+.42*math.sin(a)} or {.16,.12+(up and .2 or 0),-1.16},lhand=lasso and {-.2,.5,-.9} or {-.16,.0+(up and .2 or 0),-1.2},
			root={0,0,0,0,up and .34 or 0,0},waist={-8,index%4<2 and 8 or -8,0},neck={8,0,0},squat={up and .2 or .5},rh={index%4==1 and 30 or 8,0,14},rk={index%4==1 and -60 or -10,0,0},lh={index%4==3 and 30 or 8,0,-14},lk={index%4==3 and -60 or -10,0,0}}))
	end
	return keys
end)()})
add("kneel",{len=3.4,keys={at(0,"s",with(still,{rhand={1.05,-1.1,-.2},lhand={-1.05,-1.1,-.2}})),
	at(.5,"s",with(still,{rhand={.5,-.2,-1.0},lhand={-.4,-.3,-.9},lh={88,0,-4},lk={-88,0,0},rh={2,0,3},rk={-92,0,0},waist={-6,0,0},neck={6,0,0}})),
	at(.9,"o",with(still,{rhand={.25,.85,-1.75},lhand={-.35,.35,-1.1},lh={88,0,-4},lk={-88,0,0},rh={0,0,3},rk={-92,0,0},waist={-4,0,0},neck={16,0,0}})),
	at(2.6,"s",with(still,{rhand={.25,.92,-1.72},lhand={-.35,.38,-1.1},lh={88,0,-4},lk={-88,0,0},rh={0,0,3},rk={-92,0,0},waist={-3,0,0},neck={18,0,4}})),
	at(3.4,"s",with(still,{rhand={1.05,-1.1,-.2},lhand={-1.05,-1.1,-.2}}))},full=true})
add("cry",{len=1.2,loop=true,drops=true,keys={at(0,"s",{rhand={.36,1.5,-.74},lhand={-.36,1.5,-.74},neck={-26,0,0},waist={-15,0,0}}),at(.15,"s",{rhand={.38,1.56,-.74},lhand={-.38,1.56,-.74},neck={-22,0,0},waist={-12,0,0}}),at(.3,"s",{rhand={.36,1.5,-.74},lhand={-.36,1.5,-.74},neck={-27,0,0},waist={-16,0,0}}),at(.45,"s",{rhand={.38,1.56,-.74},lhand={-.38,1.56,-.74},neck={-22,6,0},waist={-12,0,0}}),at(.6,"s",{rhand={.36,1.48,-.74},lhand={-.36,1.48,-.74},neck={-28,8,0},waist={-17,0,0}}),at(.9,"s",{rhand={.3,1.44,-.76},lhand={-.42,1.5,-.74},neck={-26,-8,0},waist={-15,0,0}}),at(1.2,"s",{rhand={.36,1.5,-.74},lhand={-.36,1.5,-.74},neck={-26,0,0},waist={-15,0,0}})}})
add("heart",{len=2.4,effects={{.5,"love"},{.9,"love"},{1.4,"love"}},keys={at(0,"s",{rhand={1.05,-1.0,-.3},lhand={-1.05,-1.0,-.3},waist={0,0,0},neck={0,0,0}}),
	at(.4,"b",{rhand={.28,2.3,-.32},lhand={-.28,2.3,-.32},waist={4,0,0},neck={6,0,0}}),at(.9,"s",{rhand={.24,2.28,-.32},lhand={-.32,2.28,-.32},waist={2,0,-8},neck={6,0,-5}}),at(1.5,"s",{rhand={.32,2.28,-.32},lhand={-.24,2.28,-.32},waist={2,0,8},neck={6,0,5}}),
	at(1.9,"s",{rhand={.28,2.3,-.32},lhand={-.28,2.3,-.32},waist={4,0,0},neck={6,0,0}}),at(2.4,"s",{rhand={1.05,-1.0,-.3},lhand={-1.05,-1.0,-.3},waist={0,0,0},neck={0,0,0}})}})
add("blow kiss",{len=1.9,effects={{.95,"love"}},keys={at(0,"s",{rhand={1.05,-1.1,-.3},waist={0,0,0},neck={0,0,0}}),at(.34,"o",{rhand={.12,1.38,-.8},waist={3,4,0},neck={4,0,0}}),at(.72,"s",{rhand={.12,1.4,-.8},waist={5,6,0},neck={7,0,4}}),at(.98,"o",{rhand={.75,1.15,-1.85},waist={-6,10,0},neck={-2,-4,0}}),at(1.4,"s",{rhand={.95,1.0,-1.8},waist={-5,8,0},neck={2,-6,4}}),at(1.9,"s",{rhand={1.05,-1.1,-.3},waist={0,0,0},neck={0,0,0}})}})
add("scared",{len=2.4,loop=true,full=true,keys=(function()
	local keys={}
	for index=0,16 do local o=index%2==0 and 1 or -1 local look=index<5 and 34 or index<11 and -38 or 20 keys[#keys+1]=at(index*.15,"s",with(still,{rhand={.3+o*.02,1.0,-.78},lhand={-.3+o*.02,.9,-.82},waist={-18,0,o*1.2},neck={8,look,0},rh={6,0,-1},lh={10,0,1},root={0,0,o*.8,o*.02,0,0},squat={.5+o*.02}})) end
	return keys
end)()})
add("angry",{len=1.3,loop=true,full=true,sounds={{.32,"stomp"},{.97,"stomp"}},keys=(function()
	local base={rs={18,0,16},ls={18,0,-16},re={70,0,0},le={70,0,0},waist={-12,0,0},neck={-6,0,0},rh={0,0,7},lh={0,0,-7}}
	local function foot(a,s) return with(still,with(base,{[a.."h"]={46,0,5*s},[a.."k"]={-70,0,0},rs={34,0,18},ls={34,0,-18},re={104,0,0},le={104,0,0},waist={-6,8*s,-4*s},neck={-2,-10*s,0}})) end
	return {at(0,"s",with(still,base)),at(.2,"o",foot("r",1)),at(.32,"i",with(still,with(base,{squat={.22},waist={-18,0,0}}))),at(.65,"s",with(still,base)),at(.85,"o",foot("l",-1)),at(.97,"i",with(still,with(base,{squat={.22},waist={-18,0,0}}))),at(1.3,"s",with(still,base))}
end)()})
add("dizzy",{len=2.4,loop=true,full=true,stars=true,keys=(function()
	local keys={}
	for index=0,8 do local a=index*math.pi/4 keys[#keys+1]=at(index*.3,"s",with(still,{root={7*math.cos(a),0,9*math.sin(a),.16*math.sin(a),0,0},waist={9*math.cos(a+.7),0,10*math.sin(a+.7)},neck={14*math.cos(a+1.3),0,16*math.sin(a+1.3)},rs={14*math.sin(a),0,26},ls={-14*math.sin(a),0,-26},re={22,0,0},le={22,0,0},rh={6*math.cos(a),0,8},lh={-6*math.cos(a),0,-8},squat={.12}})) end
	return keys
end)()})
add("faint",{len=4.6,full=true,low=true,sounds={{1.02,"stomp"}},keys={at(0,"s",still),
	at(.34,"o",with(still,{rhand={.3,1.85,-.55},ls={-10,0,-24},waist={12,0,-5},neck={16,-10,0},root={4,0,0,0,0,.05},rh={-6,0,3},lh={8,0,-3}})),
	at(.66,"s",with(still,{rhand={.35,1.85,-.5},ls={-14,0,-30},waist={18,0,-8},neck={22,-14,0},root={12,0,-3,0,-.1,.3},rh={10,0,3},lh={-4,0,-3},rk={-18,0,0},lk={-10,0,0}})),
	at(1.02,"i",with(still,{rhand={1.5,1.2,.1},ls={20,0,-74},waist={-4,0,0},neck={-6,0,0},root={88,0,0,0,-2.42,.6},rh={12,0,8},lh={30,0,-8},lk={-50,0,0}})),
	at(1.16,"o",with(still,{rhand={1.5,1.2,.1},ls={20,0,-74},waist={0,0,0},neck={-2,14,0},root={86,0,0,0,-2.3,.6},rh={18,0,8},lh={36,0,-8},lk={-54,0,0}})),
	at(1.34,"s",with(still,{rhand={1.5,1.2,.1},ls={20,0,-74},waist={0,0,0},neck={-4,20,0},root={88,0,0,0,-2.42,.6},rh={8,0,8},lh={30,0,-8},lk={-50,0,0}})),
	at(3.3,"s",with(still,{rhand={1.5,1.18,.1},ls={20,0,-72},waist={0,0,0},neck={-4,-16,0},root={88,0,0,0,-2.42,.6},rh={8,0,8},lh={30,0,-8},lk={-50,0,0}})),
	at(3.9,"s",with(still,{rhand={1.2,-.9,.7},ls={-36,0,-16},le={6,0,0},waist={-24,0,0},neck={-6,0,0},root={34,0,0,0,-1.8,.5},rh={86,0,9},lh={96,0,-9},rk={-60,0,0},lk={-80,0,0}})),
	at(4.6,"s",still)}})
add("superhero landing",{len=2.7,full=true,stop={{.86,.1}},sounds={{.16,"jump"},{.84,"slam"}},effects={{.84,"rocks",.6},{.84,"ring",.6},{.84,"dust",.6}},keys={at(0,"s",still),
	at(.2,"o",with(still,{squat={.9},waist={-22,0,0},rs={-44,0,14},ls={-44,0,-14}})),
	at(.5,"o",with(still,{root={6,0,0,0,7,0},rs={160,0,24},ls={140,0,-40},re={10,0,0},le={10,0,0},waist={10,0,0},neck={-10,0,0},rh={40,0,6},rk={-80,0,0},lh={-10,0,-6},lk={-50,0,0}})),
	at(.84,"i",with(still,{root={-22,10,0,0,-.05,0},rhand={.35,-1.55,-1.35},ls={-50,0,-62},le={10,0,0},waist={-38,0,0},neck={-4,0,0},lh={104,0,-12},lk={-92,0,0},rh={16,0,14},rk={-112,0,0}})),
	at(1.5,"s",with(still,{root={-22,10,0,0,-.05,0},rhand={.35,-1.55,-1.35},ls={-54,0,-64},le={10,0,0},waist={-40,0,0},neck={-2,0,0},lh={104,0,-12},lk={-92,0,0},rh={16,0,14},rk={-112,0,0}})),
	at(1.85,"o",with(still,{root={-20,10,0,0,-.05,0},rhand={.35,-1.5,-1.35},ls={-50,0,-60},le={10,0,0},waist={-32,0,0},neck={40,0,0},lh={104,0,-12},lk={-92,0,0},rh={16,0,14},rk={-112,0,0}})),
	at(2.7,"s",still)}})
add("aura",{len=3.2,from=.8,loop=true,full=true,aura=true,sounds={{.1,"charge"}},effects={{.8,"ring",.1},{.8,"dust",.1},{2.0,"ring",.1}},keys=(function()
	local function pose(o,y) return with(still,{rhand={1.25+o*.02,-.25,-.55},lhand={-1.25-o*.02,-.25,-.55},waist={-4+o,0,0},neck={10+o,0,0},rh={4,0,15},lh={4,0,-15},squat={.55-y},root={0,0,0,0,y*.2,0}}) end
	local keys={at(0,"s",still),at(.45,"o",with(still,{rhand={.3,.5,-.9},lhand={-.3,.5,-.9},waist={-26,0,0},neck={-10,0,0},squat={.8},rh={4,0,10},lh={4,0,-10}})),at(.8,"b",pose(0,.2))}
	for index=1,16 do keys[#keys+1]=at(.8+index*.15,"s",pose(index==16 and 0 or index%2==0 and 1 or -1,index==16 and .2 or .2+.08*math.sin(index))) end
	return keys
end)()})
add("side flip",{len=1.3,full=true,sounds={{.26,"jump"}},step={.3,.98,6,"side"},keys={at(0,"s",still),
	at(.22,"o",with(still,{squat={.8},rs={10,0,40},ls={-20,0,-50},waist={-10,0,10},root={0,0,8,0,0,0}})),
	at(.38,"i",with(still,{root={0,0,-24,0,1.4,0},rs={0,0,150},ls={0,0,-130},rh={0,0,6},lh={0,0,-20}})),
	at(.64,"l",with(still,{root={0,0,-184,0,3.7,0},rs={70,0,20},ls={70,0,-20},re={70,0,0},le={70,0,0},rh={94,0,10},lh={94,0,-10},rk={-112,0,0},lk={-112,0,0},waist={-20,0,0}})),
	at(.9,"l",with(still,{root={0,0,-330,0,1.3,0},rs={30,0,60},ls={30,0,-60},rh={30,0,10},lh={20,0,-14},rk={-30,0,0},lk={-20,0,0}})),
	at(1.04,"o",with(still,{root={0,0,-360,0,0,0},squat={.84},rs={30,0,50},ls={30,0,-50},re={20,0,0},le={20,0,0},waist={-16,0,0}})),
	at(1.3,"s",with(still,{root={0,0,-360,0,0,0}}))}})
add("double backflip",{len=1.7,full=true,stop={{1.44,.05}},sounds={{.3,"jump"},{1.42,"stomp"}},effects={{1.42,"dust",0}},keys={at(0,"s",still),
	at(.28,"o",with(still,{rs={-54,0,12},ls={-54,0,-12},waist={-28,0,0},squat={1},neck={14,0,0}})),
	at(.44,"i",with(still,{rs={172,0,10},ls={172,0,-10},waist={14,0,0},root={18,0,0,0,1.9,0},neck={18,0,0}})),
	at(.72,"l",with(still,{rs={70,0,8},ls={70,0,-8},re={80,0,0},le={80,0,0},waist={-32,0,0},root={220,0,0,0,6.2,.3},rh={112,0,4},lh={112,0,-4},rk={-130,0,0},lk={-130,0,0},neck={-14,0,0}})),
	at(1.0,"l",with(still,{rs={70,0,8},ls={70,0,-8},re={80,0,0},le={80,0,0},waist={-32,0,0},root={450,0,0,0,6.0,.3},rh={112,0,4},lh={112,0,-4},rk={-130,0,0},lk={-130,0,0},neck={-14,0,0}})),
	at(1.28,"l",with(still,{rs={66,0,16},ls={66,0,-16},re={20,0,0},le={20,0,0},waist={-12,0,0},root={690,0,0,0,1.9,.1},rh={40,0,3},lh={40,0,-3},rk={-40,0,0},lk={-40,0,0}})),
	at(1.42,"i",with(still,{rs={50,0,22},ls={50,0,-22},re={24,0,0},le={24,0,0},waist={-30,0,0},root={720,0,0,0,0,0},squat={.95},neck={18,0,0}})),
	at(1.7,"s",with(still,{root={720,0,0,0,0,0}}))}})
add("tornado kick",{len=1.24,full=true,sounds={{.24,"jump"},{.52,"heavy"}},step={.24,.84,4},keys={at(0,"s",still),
	at(.24,"o",with(still,{root={-4,-50,0,0,0,0},waist={-8,-34,0},rs={50,30,0},re={80,0,0},ls={40,-10,-40},squat={.7},neck={0,50,0}})),
	at(.42,"i",with(still,{root={4,120,6,0,2.0,0},waist={0,10,0},rs={40,0,40},ls={60,0,-50},re={50,0,0},le={50,0,0},lh={80,0,-10},lk={-96,0,0},rh={10,0,10},rk={-50,0,0},neck={0,20,0}})),
	at(.56,"l",with(still,{root={14,310,14,0,2.3,0},waist={8,30,-10},rs={-20,0,54},ls={66,0,-40},re={20,0,0},le={70,0,0},rh={104,0,20},rk={-2,0,0},lh={-4,0,-6},lk={-64,0,0},neck={-4,-40,0}})),
	at(.7,"l",with(still,{root={10,420,8,0,1.3,0},waist={4,20,-4},rs={0,0,46},ls={50,0,-40},re={30,0,0},le={60,0,0},rh={70,0,20},rk={-30,0,0},lh={4,0,-6},lk={-20,0,0},neck={0,-20,0}})),
	at(.86,"o",with(still,{root={0,384,0,0,0,0},waist={-14,10,0},rs={50,0,10},ls={60,0,-8},re={90,0,0},le={90,0,0},rh={-14,0,8},lh={18,0,-6},squat={.66},neck={6,-16,0}})),
	at(1.24,"s",with(still,{root={0,360,0,0,0,0}}))}})
add("cross arms",{len=4.2,loop=true,keys={at(0,"s",{rhand={-.52,.34,-.72},lhand={.5,.2,-.86},waist={2,4,0},neck={4,-6,0}}),at(1.4,"s",{rhand={-.52,.38,-.74},lhand={.5,.24,-.88},waist={4,-2,0},neck={7,8,2}}),at(2.8,"s",{rhand={-.52,.34,-.72},lhand={.5,.2,-.86},waist={1,-6,0},neck={2,10,-3}}),at(4.2,"s",{rhand={-.52,.34,-.72},lhand={.5,.2,-.86},waist={2,4,0},neck={4,-6,0}})}})
add("hands on hips",{len=3.8,loop=true,keys={at(0,"s",{rhand={1.0,-.52,-.3},lhand={-1.0,-.52,-.3},waist={3,0,2},neck={4,0,0}}),at(1.9,"s",{rhand={1.0,-.5,-.3},lhand={-1.0,-.5,-.3},waist={6,4,-2},neck={9,-8,2}}),at(3.8,"s",{rhand={1.0,-.52,-.3},lhand={-1.0,-.52,-.3},waist={3,0,2},neck={4,0,0}})}})
add("sneak",{len=3.0,full=true,step={.3,2.7,7},keys=(function()
	local keys={at(0,"s",still)}
	for index=0,3 do
		local right=index%2==0 local a,b=right and "r" or "l",right and "l" or "r" local t=.3+index*.6
		local hands={rs={66,-6,10},re={96,0,0},ls={66,6,-10},le={96,0,0}}
		keys[#keys+1]=at(t,"s",with(still,with(hands,{waist={-24,right and 8 or -8,0},neck={18,right and 20 or -20,0},[a.."h"]={64,0,0},[a.."k"]={-84,0,0},[a.."a"]={-24,0,0},[b.."h"]={-8,0,0},[b.."k"]={-14,0,0},squat={.4}})))
		keys[#keys+1]=at(t+.3,"s",with(still,with(hands,{waist={-24,right and 4 or -4,0},neck={18,right and -16 or 16,0},[a.."h"]={28,0,0},[a.."k"]={-10,0,0},[b.."h"]={-26,0,0},[b.."k"]={-22,0,0},squat={.5}})))
	end
	keys[#keys+1]=at(3.0,"s",still)
	return keys
end)()})
add("come here",{len=1.9,keys={at(0,"s",{rhand={1.05,-1.0,-.3},neck={0,0,0},waist={0,0,0}}),at(.3,"o",{rhand={.85,.72,-1.75},neck={2,0,0},waist={-3,6,0}}),at(.52,"s",{rhand={.6,1.1,-1.0},neck={8,0,4},waist={2,4,0}}),at(.78,"s",{rhand={.85,.72,-1.75},neck={2,0,0},waist={-3,6,0}}),at(1.0,"s",{rhand={.6,1.1,-1.0},neck={8,0,4},waist={2,4,0}}),at(1.26,"s",{rhand={.85,.72,-1.75},neck={2,0,0},waist={-3,6,0}}),at(1.5,"s",{rhand={.6,1.12,-.98},neck={8,0,4},waist={2,4,0}}),at(1.9,"s",{rhand={1.05,-1.0,-.3},neck={0,0,0},waist={0,0,0}})}})
add("phone",{len=5,loop=true,keys={at(0,"s",{rhand={.66,1.5,-.12},lhand={-1.05,-.9,-.4},neck={-2,0,-8},waist={0,4,0}}),at(1.1,"s",{rhand={.66,1.5,-.12},lhand={-1.35,.1,-1.1},neck={2,10,-6},waist={0,8,0}}),at(1.8,"s",{rhand={.66,1.5,-.12},lhand={-1.1,-.3,-1.0},neck={-6,10,-8},waist={-2,6,0}}),at(2.7,"s",{rhand={.66,1.5,-.12},lhand={-1.2,.2,-1.1},neck={3,-14,-6},waist={0,-6,0}}),at(3.6,"s",{rhand={.66,1.5,-.12},lhand={-1.05,-.5,-.4},neck={6,-18,-8},waist={2,-8,0}}),at(5,"s",{rhand={.66,1.5,-.12},lhand={-1.05,-.9,-.4},neck={-2,0,-8},waist={0,4,0}})}})
add("confused",{len=2.6,keys={at(0,"s",{rhand={1.05,-1.0,-.3},neck={0,0,0},waist={0,0,0}}),at(.34,"o",{rhand={.5,1.95,-.28},neck={4,10,12},waist={2,4,0}}),at(.56,"s",{rhand={.56,1.84,-.36},neck={4,10,13},waist={2,4,0}}),at(.78,"s",{rhand={.48,1.98,-.26},neck={4,12,14},waist={2,4,0}}),at(1.0,"s",{rhand={.56,1.84,-.36},neck={2,6,12},waist={2,4,0}}),at(1.25,"s",{rhand={.48,1.98,-.26},neck={2,-14,-10},waist={2,-4,0}}),at(1.5,"s",{rhand={.56,1.84,-.36},neck={2,-16,-12},waist={2,-4,0}}),at(2.0,"s",{rhand={.5,1.95,-.28},neck={4,-14,-12},waist={2,-4,0}}),at(2.6,"s",{rhand={1.05,-1.0,-.3},neck={0,0,0},waist={0,0,0}})}})

-- The gun. gun={x,y,z,pitch,yaw,roll} is where its grip is, seen from the middle of the chest; both hands go to it by themselves.
-- aim={1} points it at the target. left={x,y,z,1} takes the left hand off it, charge={1} pulls the handle on top back.
-- Times in fire are shots. parts says what happens to the magazine.
local ready={gun={.34,-.28,-1.0,-30,34,-8},aim={0},left={0,0,0,0},charge={0},waist={-3,-16,0},neck={2,14,0},root={0,-8,0,0,0,0},rh={-10,0,6},lh={13,0,-6},squat={.04}}
local aimed={gun={.52,.5,-1.02,0,30,0},aim={1},left={0,0,0,0},charge={0},waist={-6,-30,0},neck={-5,30,-9},root={-3,-12,0,0,0,-.05},rh={-20,0,7},lh={22,0,-7},squat={.1}}
add("gun hold",{len=3.4,loop=true,gun=true,keys={at(0,"s",ready),at(1.7,"s",with(ready,{gun={.34,-.24,-1.0,-28,34,-8},waist={-2,-16,0}})),at(3.4,"s",ready)}})
add("aim",{len=2.6,from=.22,loop=true,full=true,gun=true,sounds={{.05,"raise"}},keys={at(0,"s",ready),at(.22,"o",aimed),at(1.4,"s",with(aimed,{gun={.52,.515,-1.02,0,30,0},waist={-5,-30,0}})),at(2.6,"s",aimed)}})
add("shoot",{len=.95,full=true,gun=true,fire={.26},sounds={{.04,"raise"}},keys={at(0,"s",ready),at(.2,"o",aimed),at(.66,"s",aimed),at(.95,"s",ready)}})
add("double tap",{len=1.05,full=true,gun=true,fire={.24,.38},sounds={{.04,"raise"}},keys={at(0,"s",ready),at(.19,"o",aimed),at(.76,"s",aimed),at(1.05,"s",ready)}})
add("burst",{len=1.35,full=true,gun=true,fire={.24,.325,.41,.66,.745,.83},sounds={{.04,"raise"}},keys={at(0,"s",ready),at(.19,"o",aimed),at(1.08,"s",with(aimed,{squat={.14}})),at(1.35,"s",ready)}})
add("full auto",{len=2.75,full=true,gun=true,fire=(function() local list={} for index=0,23 do list[#list+1]=.28+index*.088 end return list end)(),sounds={{.04,"raise"}},keys={at(0,"s",ready),at(.22,"o",with(aimed,{squat={.18},waist={-10,-30,0}})),at(2.44,"s",with(aimed,{squat={.24},waist={-14,-30,0}})),at(2.75,"s",ready)}})
local low={gun={.62,-.3,-.72,0,26,-6},aim={1},left={0,0,0,0},charge={0},waist={-8,-26,0},neck={2,26,0},root={-4,-10,0,0,0,0},rh={-20,0,9},lh={24,0,-9},squat={.22}}
add("hip fire",{len=1.9,full=true,gun=true,fire=(function() local list={} for index=0,12 do list[#list+1]=.22+index*.096 end return list end)(),keys={at(0,"s",ready),at(.18,"o",low),at(.8,"s",with(low,{waist={-8,-38,0},squat={.26}})),at(1.5,"s",with(low,{waist={-10,-16,0},squat={.28}})),at(1.9,"s",ready)}})
local knee=with(aimed,{lh={88,0,-4},lk={-88,0,0},rh={4,0,8},rk={-96,0,0},squat={0},waist={-8,-28,0},root={-2,-12,0,0,0,0}})
add("crouch shot",{len=2.1,full=true,gun=true,fire={.62,.9,1.18},sounds={{.1,"raise"}},keys={at(0,"s",ready),at(.44,"o",knee),at(1.55,"s",knee),at(2.1,"s",ready)}})
add("jump shot",{len=1.5,full=true,gun=true,fire={.42,.52,.62,.72},sounds={{.16,"jump"},{1.02,"stomp"}},effects={{1.02,"dust",0}},keys={at(0,"s",ready),at(.18,"o",with(ready,{squat={.9},waist={-20,-10,0}})),at(.44,"o",with(aimed,{root={4,-12,0,0,3.2,0},rh={34,0,7},rk={-70,0,0},lh={-16,0,-7},lk={-40,0,0},squat={0}})),at(.74,"s",with(aimed,{root={2,-12,0,0,2.9,0},rh={30,0,7},rk={-62,0,0},lh={-12,0,-7},lk={-36,0,0},squat={0}})),at(1.02,"i",with(aimed,{squat={.85},waist={-20,-20,0}})),at(1.5,"s",ready)}})
local tuck={gun={.3,-.1,-.85,-10,50,-10},aim={0},left={0,0,0,0},charge={0},waist={-46,0,0},neck={-30,0,0},rh={112,0,6},lh={112,0,-6},rk={-128,0,0},lk={-128,0,0}}
add("roll shot",{len=1.9,full=true,gun=true,low=true,fire={1.0,1.085,1.17,1.255},sounds={{.1,"jump"},{.36,"stomp"}},step={.1,.78,9},keys={at(0,"s",ready),
	at(.16,"o",with(tuck,{root={-50,0,0,0,-1.1,0},rh={70,0,6},lh={50,0,-6},rk={-90,0,0},lk={-60,0,0},waist={-36,0,0}})),
	at(.42,"l",with(tuck,{root={-190,0,0,0,-1.55,0}})),at(.64,"l",with(tuck,{root={-310,0,0,0,-1.5,0}})),
	at(.84,"o",with(knee,{root={-362,-12,0,0,-1.0,0}})),at(1.45,"s",with(knee,{root={-362,-12,0,0,-1.0,0}})),at(1.9,"s",with(ready,{root={-360,-8,0,0,0,0}}))}})
local work={gun={.36,.06,-.92,14,30,-30},aim={0},left={0,0,0,0},charge={0},waist={-6,-14,0},neck={-20,16,0},root={0,-8,0,0,0,0},rh={-8,0,6},lh={12,0,-6},squat={.06}}
add("reload",{len=2.5,gun=true,parts={{.44,"out"},{.86,"hand"},{1.34,"in"}},sounds={{.4,"mag-out"},{1.28,"mag-in"},{1.84,"bolt"}},keys={at(0,"s",ready),
	at(.24,"o",work),
	at(.38,"s",with(work,{left={-.02,-.42,-1.25,1}})),
	at(.52,"o",with(work,{left={-.3,-.95,-1.05,1},gun={.36,.1,-.92,20,30,-34}})),
	at(.84,"s",with(work,{left={-.75,-1.0,-.35,1},neck={-22,24,0}})),
	at(1.16,"s",with(work,{left={-.06,-.75,-1.15,1}})),
	at(1.34,"i",with(work,{left={0,-.38,-1.25,1},gun={.36,.12,-.92,16,30,-30}})),
	at(1.46,"o",with(work,{left={0,-.36,-1.25,1},gun={.36,.04,-.92,12,30,-28}})),
	at(1.72,"s",with(work,{gun={.36,.12,-.94,8,30,10},left={.1,.72,-.72,1},neck={-14,14,0}})),
	at(1.86,"o",with(work,{gun={.36,.12,-.94,10,30,10},left={.24,.74,-.42,1},charge={1},neck={-14,12,0}})),
	at(1.94,"l",with(work,{gun={.36,.1,-.96,6,30,10},left={.2,.76,-.46,1},charge={0},neck={-14,12,0}})),
	at(2.5,"s",ready)}})
add("inspect",{len=3.6,gun=true,sounds={{2.5,"bolt"}},keys={at(0,"s",ready),
	at(.5,"s",with(work,{gun={.3,.3,-1.0,24,62,-14},neck={-12,14,0}})),at(1.25,"s",with(work,{gun={.3,.34,-1.0,26,64,-10},neck={-12,8,4}})),
	at(1.8,"s",with(work,{gun={.18,.3,-1.0,18,-16,66},left={-.5,-.1,-1.0,1},neck={-14,6,-4}})),at(2.35,"s",with(work,{gun={.18,.32,-1.0,20,-18,70},left={.1,.72,-.78,1},neck={-16,2,-4}})),
	at(2.55,"o",with(work,{gun={.18,.32,-1.0,20,-18,68},left={.24,.74,-.5,1},charge={1},neck={-16,2,-4}})),at(2.66,"l",with(work,{gun={.18,.32,-1.0,18,-16,66},left={.2,.74,-.56,1},charge={0},neck={-16,2,-4}})),
	at(3.6,"s",ready)}})
add("draw gun",{len=.66,gun=true,hold={{.26,"hand"}},sounds={{.16,"raise"}},keys={at(0,"s",with(ready,{gun={.5,.5,-.5,40,0,0},left={-.8,-1.0,-.3,1},waist={0,0,0},neck={0,0,0}})),at(.26,"o",with(ready,{gun={.6,.7,-.6,60,10,0},left={-.5,-.4,-.9,1},waist={4,-16,0},neck={0,10,0}})),at(.66,"s",ready)}})
add("holster",{len=.7,gun=true,hold={{.4,"back"}},sounds={{.3,"raise"}},keys={at(0,"s",ready),at(.4,"s",with(ready,{gun={.6,.7,-.6,60,10,0},left={-.6,-.6,-.8,1},waist={4,-14,0},neck={0,8,0}})),at(.7,"s",with(ready,{gun={.6,.7,-.6,60,10,0},left={-.9,-1.0,-.3,1},waist={0,0,0},neck={0,0,0}}))}})

-- Emotes Roblox made itself. They are animations of the site, one for each kind of body.
local tracks={
	wave={R6={128777973},R15={507770239}},point={R6={128853357},R15={507770453}},cheer={R6={129423030},R15={507770677}},laugh={R6={129423131},R15={507770818}},
	dance={R6={182435998,182491037,182491065},R15={507771019,507771955,507772104},loop=true},["dance 2"]={R6={182436842,182491248,182491277},R15={507776043,507776720,507776879},loop=true},["dance 3"]={R6={182436935,182491368,182491423},R15={507777268,507777451,507777623},loop=true},
}
kit.Tracks=tracks
kit.Chains={combo={"slash","backslash","thrust","spin slash","overhead"},["super combo"]={"dash","cross slash","uppercut","whirlwind","slam","flourish"},["ultra combo"]={"iaido","triple thrust","cross slash","whirlwind","sword wave","heavy slash","slam","flourish"},
	["gun combo"]={"burst","roll shot","crouch shot","jump shot","full auto","reload"},["fight combo"]={"punch","kick","tornado kick"}}

-- What the lists show, in this order: name, icon, words for the button.
kit.Emotes={"wave","dance","dance 2","dance 3","griddy","floss","take the l","moonwalk","robot","breakdance","running man","disco","twist","chicken dance","sprinkler","worm","hype","macarena","gangnam","air guitar","headbang","dab","backflip","frontflip","double backflip","side flip","cartwheel","handstand","spin","tornado kick","superhero landing","aura","cheer","laugh","clap","victory","flex","bow","kneel","salute","point","come here","heart","blow kiss","kick","punch","fight combo","pushups","jumping jacks","zombie","sneak","facepalm","shrug","think","confused","nod","no","cross arms","hands on hips","phone","cry","scared","angry","dizzy","faint","stretch","look around","sit","sleep","meditate","t-pose"}
kit.Blades={"combo","super combo","ultra combo","slash","backslash","cross slash","heavy slash","overhead","uppercut","thrust","triple thrust","spin slash","whirlwind","dash","iaido","slam","sword wave","block","flourish"}
kit.Shots={"shoot","double tap","burst","full auto","hip fire","crouch shot","jump shot","roll shot","gun combo","aim","reload","inspect"}

-- ---------- reading a move
-- Every channel trails the body a little: the hand comes after the elbow and the blade after the hand. That is what makes it look alive.
local trails={re=.028,le=.028,neck=.04,sword=.03,rs=.01,ls=.014,lhand=.012,rk=.008,lk=.008}
local function compile(move)
	if move.Channels then return move.Channels end
	local channels={}
	for _,frame in ipairs(move.keys) do
		for key,value in pairs(frame) do
			if type(key)=="string" then
				local list=channels[key]
				if not list then list={Out={0,0,0,0,0,0},Lag=(move.low or move.gun) and 0 or trails[key] or 0} channels[key]=list end
				list[#list+1]={frame[1],frame[2],value}
			end
		end
	end
	-- A joint that is only named in some frames is straight in the others.
	for key,list in pairs(channels) do
		if #list<#move.keys then
			local named={}
			for _,entry in ipairs(list) do named[entry[1]]=true end
			for _,frame in ipairs(move.keys) do if not named[frame[1]] then list[#list+1]={frame[1],frame[2],{0,0,0,0,0,0}} end end
			table.sort(list,function(a,b) return a[1]<b[1] end)
		end
		-- How fast it goes through each frame. Without this every frame would be a stop, and that looks like a machine.
		local count=#list
		for index=1,count do list[index][4]={0,0,0,0,0,0} end
		local function pass(before,here,after,next_)
			if next_[2]~="s" or here[2]~="s" then return end
			local h0,h1=here[1]-before[1],next_[1]-after[1]
			if h0<=0 or h1<=0 then return end
			for part=1,6 do
				local d0=((here[3][part] or 0)-(before[3][part] or 0))/h0
				local d1=((next_[3][part] or 0)-(after[3][part] or 0))/h1
				if d0*d1>0 then
					local w0,w1=2*h1+h0,h1+2*h0
					local speed=(w0+w1)/(w0/d0+w1/d1)
					here[4][part],after[4][part]=speed,speed
				end
			end
		end
		for index=2,count-1 do pass(list[index-1],list[index],list[index],list[index+1]) end
		if move.loop then
			local from=move.from or 0
			for index=1,count-2 do if math.abs(list[index][1]-from)<.001 then pass(list[count-1],list[count],list[index],list[index+1]) break end end
		end
	end
	move.Channels=channels
	return channels
end
local function sample(move,time,rounds)
	local channels=compile(move)
	local from=move.from or 0
	for _,list in pairs(channels) do
		local out=list.Out
		local when=time-list.Lag
		if when<from and move.loop and (rounds or 0)>0 then when+=move.len-from end
		if when<0 then when=0 end
		local after=#list
		for index,entry in ipairs(list) do if entry[1]>when then after=index break end end
		local b=list[after]
		local a=list[math.max(1,b[1]>when and after-1 or after)]
		local long=b[1]-a[1]
		local part=long>0 and clamp((when-a[1])/long,0,1) or 1
		if b[2]=="s" and long>0 then
			local p2=part*part local p3=p2*part
			local ka,kb,ma,mb=2*p3-3*p2+1,3*p2-2*p3,(p3-2*p2+part)*long,(p3-p2)*long
			for index=1,6 do out[index]=ka*(a[3][index] or 0)+kb*(b[3][index] or 0)+ma*a[4][index]+mb*b[4][index] end
		else
			local done=long>0 and (eases[b[2]] or eases.s)(part) or 1
			for index=1,6 do local x,y=a[3][index] or 0,b[3][index] or 0 out[index]=x+(y-x)*done end
		end
	end
	return channels
end
local function turn(p) return CFrame.fromEulerAnglesYXZ(rad(p[1]),rad(p[2]),rad(p[3])) end

-- ---------- a body
local Rig={}
Rig.__index=Rig
function kit.Body(model)
	local humanoid=model:FindFirstChildOfClass("Humanoid")
	local root=model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then return nil end
	local kind=humanoid.RigType==Enum.HumanoidRigType.R15 and "R15" or "R6"
	local self=setmetatable({Model=model,Humanoid=humanoid,Root=root,Kind=kind,Joints={},Fade=1,FadeTime=.15},Rig)
	local wanted={}
	for key,name in pairs(joints[kind]) do wanted[name]=key end
	-- A newer R15 body has AnimationConstraints where an older one has Motor6Ds.
	for _,object in ipairs(model:GetDescendants()) do
		local key=wanted[object.Name]
		if key and not self.Joints[key] then
			if object:IsA("Motor6D") then
				self.Joints[key]={Object=object,C0=object.C0,C1=object.C1,Part=object.Part1}
			elseif object.ClassName=="AnimationConstraint" and object.Attachment0 and object.Attachment1 then
				self.Joints[key]={Object=object,C0=object.Attachment0.CFrame,C1=object.Attachment1.CFrame,Part=object.Attachment1.Parent}
			end
		end
	end
	if not self.Joints.root or not self.Joints.rs then return nil end
	for _,joint in pairs(self.Joints) do
		joint.Turn=joint.C0.Rotation joint.Back=joint.Turn:Inverse()
		joint.Base=none joint.Last=none
	end
	self.Scale=root.Size.Y/2
	self.Torso=model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or root
	self.Hand=model:FindFirstChild("RightHand") or model:FindFirstChild("Right Arm")
	for _,side in ipairs({"r","l"}) do
		local shoulder=self.Joints[side.."s"]
		if shoulder then
			local reach={From=shoulder.C0.Position}
			if kind=="R15" and self.Joints[side.."e"] and self.Joints[side.."w"] then
				local elbow,wrist=self.Joints[side.."e"],self.Joints[side.."w"]
				reach.Upper=math.abs(elbow.C0.Y-shoulder.C1.Y)
				reach.Lower=math.abs(wrist.C0.Y-elbow.C1.Y)+math.abs(wrist.C1.Y)
				-- The arm does not hang under its pivot but beside it.
				reach.Side=elbow.C0.X-shoulder.C1.X+wrist.C0.X-elbow.C1.X-wrist.C1.X
			else
				reach.Upper=shoulder.Part.Size.Y*.5+shoulder.C1.Y-.12
				reach.Side=-shoulder.C1.X
			end
			reach.Scale=(reach.Upper+(reach.Lower or 0))/(reach.Lower and 1.95 or 1.45)
			self[side.."Reach"]=reach
		end
	end
	if kind=="R15" and self.Joints.rk and self.Joints.ra then
		self.Thigh,self.Shin=math.abs(self.Joints.rk.C0.Y-self.Joints.rh.C1.Y),math.abs(self.Joints.ra.C0.Y-self.Joints.rk.C1.Y)
		self.Leg=(math.abs(self.Joints.rk.C0.Y-self.Joints.rh.C1.Y)+math.abs(self.Joints.ra.C0.Y-self.Joints.rk.C1.Y))/2
	end
	return self
end
-- Two bones to a place: how the shoulder turns and how far the elbow closes.
local function spotOf(reach,place) return V(place[1]*math.abs(reach.From.X),reach.From.Y+(place[2]-.55)*reach.Scale,place[3]*reach.Scale) end
local function reachFor(reach,target,right,six)
	target-=reach.From
	local long=target.Magnitude
	if long<.05 then return none,0,V() end
	local way=target/long
	if six then
		-- One stiff arm points there. It slides a little into the shoulder when that is nearer than the arm is long.
		local down=V(reach.Side,-reach.Upper,0).Unit
		local axis=down:Cross(way)
		local angle=math.acos(clamp(down:Dot(way),-1,1))
		local spin=axis.Magnitude>.001 and CFrame.fromAxisAngle(axis.Unit,angle) or angle>1 and CFrame.Angles(math.pi,0,0) or none
		return spin,0,way*clamp(long-math.sqrt(reach.Upper*reach.Upper+reach.Side*reach.Side),-.6,.1)
	end
	local a,b=reach.Upper,reach.Lower
	long=clamp(math.sqrt(math.max(0,long*long-reach.Side*reach.Side)),math.abs(a-b)+.05,a+b-.01)
	local bend=math.acos(clamp((long*long-a*a-b*b)/(2*a*b),-1,1))
	local hand=V(reach.Side,-a-b*math.cos(bend),-b*math.sin(bend)).Unit
	local hint=V(right and .75 or -.75,-1,.45)
	local side=hint:Cross(way)
	if side.Magnitude<.01 then side=V(1,0,0) end
	side=side.Unit
	local x=V(1,0,0)
	x=(x-hand*x:Dot(hand)).Unit
	local from=CFrame.fromMatrix(V(),hand,x,hand:Cross(x))
	local to=CFrame.fromMatrix(V(),way,side,way:Cross(side))
	return to*from:Inverse(),bend,V()
end
local blank={0,0,0,0,0,0}
-- Turns the numbers of a pose into what the joints of this body need.
function Rig:Solve(move,time,out,rounds)
	local pose=sample(move,time,rounds)
	local J,s,six=self.Joints,self.Scale,self.Kind=="R6"
	local function put(key,spin,shift)
		local joint=J[key]
		if not joint then return end
		local value=joint.Back*spin*joint.Turn
		if shift then value=value+joint.Back*shift end
		out[key]=value
	end
	local drop=pose.squat and pose.squat.Out[1] or 0
	local bend=0
	if drop>0 and self.Leg then bend=math.deg(math.acos(clamp(1-drop*s/(2*self.Leg),-1,1))) end
	local gun=self.Gun
	local hold=gun and gun.InHand and pose.gun and self:Hold(pose) or nil
	if hold and pose.waist then pose.waist.Out[1]+=math.deg(gun.Kick[2])*.3+(self.Lift or 0)*.35 end
	if hold and pose.neck then pose.neck.Out[1]+=(self.Lift or 0)*.5 end
	if six and not move.low and pose.rk and pose.lk and pose.rh and pose.lh then
		for _,pair in ipairs({{"l","r"},{"r","l"}}) do
			local front,rear=pair[1],pair[2]
			local k=clamp((-pose[front.."k"].Out[1]-40)/40,0,1)*clamp((-pose[rear.."k"].Out[1]-40)/40,0,1)*clamp((pose[front.."h"].Out[1]-50)/34,0,1)*(1-clamp(pose[rear.."h"].Out[1]/40,0,1))
			if k>0 then for key,value in pairs({[front.."h"]=56,[rear.."h"]=-56}) do pose[key].Out[1]+=(value-pose[key].Out[1])*k end pose[front.."k"].Out[1]*=1-k pose[rear.."k"].Out[1]*=1-k end
		end
	end
	local waist=pose.waist and turn(pose.waist.Out)
	local root=pose.root and pose.root.Out or (pose.squat or six and waist) and blank
	if root then
		local down=root[5]
		if six and down<0 and not move.low then down*=.25 end
		-- The leg that reaches lowest stands on the floor, however far the other one is out.
		if not move.low and math.abs(root[1])<34 and math.abs(root[3])<34 and (pose.rh or pose.lh) then
			local near=1-clamp((down-.06)/.5,0,1)
			if near>0 then
				local lowest=0
				local stand=six and 2*s or self.Thigh and self.Thigh+self.Shin or 2*s
				for _,side in ipairs({"r","l"}) do
					local hip,knee=pose[side.."h"] and pose[side.."h"].Out or blank,pose[side.."k"] and pose[side.."k"].Out[1] or 0
					local out_=math.cos(rad(hip[3]+(side=="r" and 1 or -1)*0+root[3]))
					local deep
					if six or not self.Thigh then deep=2*s*math.cos(rad(hip[1]+knee*.35+root[1]))*out_
					else deep=(self.Thigh*math.cos(rad(hip[1]+bend+root[1]))+self.Shin*math.cos(rad(hip[1]+knee-bend+root[1])))*out_ end
					lowest=math.max(lowest,deep)
				end
				local want=-(stand-lowest)/s-(six and drop*.08 or 0)
				down=down+(want-down)*near-(six and 0 or drop*(1-near))
			else down-=six and drop*.22 or drop end
		else down-=six and drop*.22 or drop end
		local whole=C(root[4]*s,down*s,root[6]*s)*turn(root)
		if six and waist then whole=whole*waist end
		local joint=J.root
		out.root=joint.C0:Inverse()*whole*joint.C0
	end
	if waist and not six then put("waist",waist) end
	if pose.neck then put("neck",turn(pose.neck.Out)) end
	for _,side in ipairs({"r","l"}) do
		local hand=pose[side.."hand"]
		local elbow=pose[side.."e"] and pose[side.."e"].Out[1]
		local reach=self[side.."Reach"]
		local goal=hand and spotOf(reach,hand.Out) or nil
		if hold then
			if side=="r" then goal=(hold*gun.RightAt).Position
			else
				goal=(hold*gun.LeftAt).Position
				local free=pose.left and pose.left.Out or blank
				if free[4]>0 then goal=goal:Lerp(spotOf(reach,free),clamp(free[4],0,1)) end
			end
		end
		if goal then
			local spin,closed,shift=reachFor(reach,goal,side=="r",six)
			put(side.."s",spin,six and shift or nil)
			if not six then put(side.."e",CFrame.Angles(closed,0,0)) end
		elseif pose[side.."s"] then
			local spin=turn(pose[side.."s"].Out)
			if six then put(side.."s",spin*CFrame.Angles(rad((elbow or 0)*.42),0,0))
			else put(side.."s",spin) if elbow then put(side.."e",turn(pose[side.."e"].Out)) end end
		end
		local hip,knee=pose[side.."h"],pose[side.."k"]
		local low=knee and knee.Out[1] or 0
		if six then
			local lean=waist and waist:Inverse() or none
			if hip then put(side.."h",lean*turn(hip.Out)*CFrame.Angles(rad(low*.35),0,0))
			elseif waist and not move.full and J[side.."h"] then
				local joint=J[side.."h"]
				out[side.."h"]=joint.Back*lean*joint.Turn*joint.Base
			elseif waist then put(side.."h",lean) end
		elseif hip or bend>0 then
			local p=hip and hip.Out or blank
			put(side.."h",turn({p[1]+bend,p[2],p[3]}))
			put(side.."k",CFrame.Angles(rad(low-2*bend),0,0))
			local foot=pose[side.."a"] and pose[side.."a"].Out[1]
			-- The sole stays flat while the body is upright.
			local flat=not move.low and math.abs((root or blank)[1])<30 and clamp(-(p[1]+low-bend),-35,35) or -12
			put(side.."a",CFrame.Angles(rad(foot~=nil and foot~=0 and foot or flat),0,0))
		end
	end
	return pose
end
-- Where the gun is right now, seen from the chest: what the move says, pointed at the target, with the kick of the last shot.
function Rig:Hold(pose)
	local gun,s=self.Gun,self.Scale
	local g=pose.gun.Out
	local place=V(g[1],g[2],g[3])*s
	local at=C(place)*turn({g[4],g[5],g[6]})
	local weight=pose.aim and clamp(pose.aim.Out[1],0,1) or 0
	self.Lift=0
	if weight>0 and self.Sight then
		local way=self.Torso.CFrame:PointToObjectSpace(self.Sight)-place-V(0,gun.Muzzle.Y,0)
		if way.Magnitude>2 then
			way=way.Unit
			local yaw,pitch=clamp(math.atan2(-way.X,-way.Z),rad(-75),rad(75)),clamp(math.asin(way.Y),rad(-55),rad(60))
			local pivot=V(.3,.5,0)*s
			local raised=C(pivot+CFrame.Angles(pitch*.8,0,0)*(place-pivot))*CFrame.fromEulerAnglesYXZ(pitch,yaw,rad(g[6]))
			at=at:Lerp(raised,weight)
			local look=self.Root.CFrame:PointToObjectSpace(self.Sight)
			self.Lift=clamp(math.deg(math.atan2(look.Y,V(look.X,0,look.Z).Magnitude)),-35,40)*weight
		end
	end
	local kick=gun.Kick
	at=at*C(0,0,kick[1]*s)*CFrame.Angles(kick[2],kick[3],0)
	gun.Pull=pose.charge and clamp(pose.charge.Out[1],0,1) or 0
	gun.At=at
	return at
end
function Rig:Switch(move,fade)
	self.Now=move and {Move=move,At=0,Last=-1} or nil
	self.Fade,self.FadeTime=0,math.max(.02,fade or .15)
	for _,joint in pairs(self.Joints) do joint.From=joint.Last end
	if self.Grip then self.Grip.From=self.Grip.Last end
	if self.Gun then self.Gun.From=self.Gun.Last end
end
-- One frame. The Animator wrote its pose just before, so what is there now is where the body would be without us.
function Rig:Step(dt)
	for _,joint in pairs(self.Joints) do
		local now=joint.Object.Transform
		if not (joint.Wrote and now:FuzzyEq(joint.Wrote,1e-4)) then joint.Base=now end
	end
	self.Fade=math.min(1,self.Fade+dt/self.FadeTime)
	-- A hard hit stands still for a blink.
	if self.Halt and self.Halt>0 then self.Halt-=dt dt*=.05 end
	local soft=eases.s(self.Fade)
	local now=self.Now
	local out={}
	local pose
	if now then
		now.Last=now.At
		now.At+=dt*(now.Speed or 1)
		local move=now.Move
		if now.At>=move.len then
			if move.loop then local from=move.from or 0 now.At=from+(now.At-from)%(move.len-from) now.Last=now.At-dt*(now.Speed or 1) now.Rounds=(now.Rounds or 0)+1 else now.At=move.len now.Done=true end
		end
		pose=self:Solve(move,now.At,out,now.Rounds)
	end
	local full=now and now.Move.full
	for key,joint in pairs(self.Joints) do
		local target=out[key] or full and none or joint.Base
		if key=="neck" and self.Gaze and not out.neck then target=(joint.Back*self.Gaze*joint.Turn)*target end
		if self.Fade<1 then target=(joint.From or joint.Base):Lerp(target,soft) end
		joint.Last=target
		if now or self.Fade<1 or key=="neck" and self.Gaze then
			joint.Object.Transform=target
			joint.Wrote=joint.Object.Transform
		elseif joint.Wrote then
			joint.Object.Transform=joint.Base
			joint.Wrote=nil
		end
	end
	local grip=self.Grip
	if grip and grip.InHand then
		local want=pose and pose.sword and turn(pose.sword.Out) or CFrame.Angles(rad(-34),0,0)
		if self.Fade<1 and grip.From then want=grip.From:Lerp(want,soft) end
		grip.Last=want
		grip.Joint.C0=grip.Palm*want
	end
	local gun=self.Gun
	if gun and gun.InHand then
		local want=pose and pose.gun and gun.At or gun.Last
		if self.Fade<1 and gun.From then want=gun.From:Lerp(want,soft) end
		gun.Last=want
		gun.Joint.C0=want
	end
	return now
end


-- ---------- what the weapons are made of
local colors={blue=Color3.fromRGB(64,150,255),red=Color3.fromRGB(255,48,48),green=Color3.fromRGB(56,255,120),purple=Color3.fromRGB(160,76,255),pink=Color3.fromRGB(255,96,200),gold=Color3.fromRGB(255,186,48),yellow=Color3.fromRGB(255,226,64),white=Color3.fromRGB(232,240,255),orange=Color3.fromRGB(255,122,36),cyan=Color3.fromRGB(60,236,255),black=Color3.fromRGB(48,34,74)}
kit.Colors=colors
local function tint(value) return typeof(value)=="Color3" and value or colors[tostring(value or "blue"):lower()] or colors.blue end
-- Where the middle of each mesh is and how big it is, as it came out of Blender.
local shapes={
	["sword-body"]={At=V(0.0,0.0,-1.78),Size=V(0.32,1.9811,5.56)},
	["sword-glow"]={At=V(0.0,0.0,-1.1992),Size=V(0.36,0.1427,3.9685)},
	["rifle-body"]={At=V(0.0048,0.2954,-0.6816),Size=V(0.336,1.2476,4.1664)},
	["rifle-mag"]={At=V(0.0,-0.1849,-0.5494),Size=V(0.2032,1.0839,0.4893)},
	["rifle-bolt"]={At=V(0.0459,0.456,-0.3036),Size=V(0.11,0.0847,0.3528)},
	["rifle-charge"]={At=V(0.0,0.5496,0.1884),Size=V(0.348,0.0432,0.2472)},
}
local looks={["sword-body"]={Color3.fromRGB(196,200,210),.1},["rifle-body"]={Color3.fromRGB(58,60,66),.04},["rifle-mag"]={Color3.fromRGB(170,146,108),0},["rifle-bolt"]={Color3.fromRGB(190,192,198),.15},["rifle-charge"]={Color3.fromRGB(64,66,72),.05}}
local skins={sword={"sword-color.jpg","sword-rough.jpg","sword-metal.jpg","sword-normal.jpg"},rifle={"rifle-color.jpg","rifle-rough.jpg","rifle-metal.jpg","rifle-normal.jpg"}}
local noises={shot={"shot-1","shot-2","shot-3"},dry={"dry"},["mag-out"]={"mag-out"},["mag-in"]={"mag-in"},bolt={"bolt"},shell={"shell-1","shell-2"},hit={"hit-1","hit-2"},raise={"raise"},slash={"swing-1","swing-2"},lunge={"swing-1"},heavy={"swing-3"},unsheath={"unsheath"},sheath={"sheath"},clash={"clash"},boom={"slam"},slam={"slam"}}
local pictures={flash="flash.png",hole="hole.png",crack="crack.png",arc="arc.png",sweep="sweep.png",flame="flame.png"}
local marks={mesh="version 2.00",jpg="\255\216",png="\137PNG",ogg="OggS"}
local assets={}
kit.Assets=assets
-- The files are on GitHub. Each is fetched once and stays in the folder. Gives back where it is, or its content where files are not possible.
local function fetch(name)
	local mark=marks[name:match("%.(%w+)$")]
	local path=kit.Folder.."/CompanionArms-2-"..name
	local data=isfile and isfile(path) and readfile(path) or nil
	if data and data:sub(1,#mark)==mark then return path,data end
	data=game:HttpGet(kit.Source.."arms-2/"..name)
	assert(data:sub(1,#mark)==mark,name.." could not be downloaded")
	if writefile then
		if makefolder and isfolder and not isfolder(kit.Folder) then makefolder(kit.Folder) end
		writefile(path,data)
		return path,data
	end
	return nil,data
end
local function meshFrom(name)
	local service=game:GetService("AssetService")
	local options={CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise}
	local path,data=fetch(name..".mesh")
	if path and getcustomasset then
		local ok,part=pcall(function() return service:CreateMeshPartAsync(Content.fromUri(getcustomasset(path)),options) end)
		if ok and part then return part end
	end
	local mesh=service:CreateEditableMesh()
	local _,_,_,count,faces,from=string.unpack("<HBBII",data,14)
	local points,normals={},{}
	for index=1,count do
		local x,y,z,a,b,c=string.unpack("<ffffff",data,from+(index-1)*40)
		points[index],normals[index]=mesh:AddVertex(V(x,y,z)),mesh:AddNormal(V(a,b,c))
	end
	from+=count*40
	for index=0,faces-1 do
		local a,b,c=string.unpack("<III",data,from+index*12)
		mesh:SetFaceNormals(mesh:AddTriangle(points[a+1],points[b+1],points[c+1]),{normals[a+1],normals[b+1],normals[c+1]})
	end
	return service:CreateMeshPartAsync(Content.fromObject(mesh),options)
end
local pieces={}
local function prepare(what)
	if kit.Fetching and kit.Fetching[what] or pieces[what] then return end
	kit.Fetching=kit.Fetching or {}
	kit.Fetching[what]=true
	task.spawn(function()
		local made={}
		local ok,problem=pcall(function()
			local skin,plain
			local files,done={},0
			for index,name in ipairs(skins[what]) do task.spawn(function() local fine,path=pcall(fetch,name) files[index]=fine and path or nil done+=1 end) end
			for name in pairs(shapes) do if name:match("^%a+")==what then made[name]=meshFrom(name) end end
			local t=os.clock()
			while done<4 and os.clock()-t<30 do task.wait(.05) end
			-- As editable pictures: a local file is not allowed on this material by itself. If that fails, the color alone still goes on.
			if getcustomasset and files[1] then
				local service=game:GetService("AssetService")
				local look=Instance.new("SurfaceAppearance")
				local fine=pcall(function() for index,key in ipairs({"ColorMap","RoughnessMap","MetalnessMap","NormalMap"}) do look[key.."Content"]=Content.fromObject(service:CreateEditableImageAsync(Content.fromUri(getcustomasset(assert(files[index]))))) end end)
				if fine then skin=look else look:Destroy() plain=Content.fromUri(getcustomasset(files[1])) end
			end
			for name,part in pairs(made) do
				local look=looks[name]
				if look then
					part.Color,part.Reflectance,part.Material=look[1],(skin or plain) and 0 or look[2],(skin or plain) and Enum.Material.SmoothPlastic or Enum.Material.Metal
					if skin then skin:Clone().Parent=part elseif plain then part.TextureContent=plain part.Color=Color3.new(1,1,1) end
				else part.Material=Enum.Material.Neon part.CastShadow=false end
			end
		end)
		kit.Fetching[what]=nil
		if ok then pieces[what]=made else kit.ArmsProblem=tostring(problem) end
	end)
end
-- Sounds and pictures, in the background.
local function prepareRest()
	if kit.Resting then return end
	kit.Resting=true
	task.spawn(function()
		if not getcustomasset then return end
		for key,file in pairs(pictures) do local ok,path=pcall(fetch,file) if ok and path then assets[key]=getcustomasset(path) end end
		for key,list in pairs(noises) do
			local found={}
			for _,file in ipairs(list) do local ok,path=pcall(fetch,file..".ogg") if ok and path then found[#found+1]=getcustomasset(path) end end
			if #found>0 then assets[key]=found end
		end
	end)
end
-- Fetches the sword and the gun. Until they are here simple ones take their place.
function kit.Prepare() prepare("sword") prepare("rifle") prepareRest() end
function kit.SwordReady() return pieces.sword~=nil end
function kit.GunReady() return pieces.rifle~=nil end
local function settle(piece,model)
	piece.CanCollide,piece.CanQuery,piece.CanTouch,piece.Massless,piece.Anchored=false,false,false,true,false
	piece.Parent=model
	return piece
end
local function glue(a,b) local weld=Instance.new("WeldConstraint") weld.Part0,weld.Part1,weld.Parent=a,b,b return b end
local function light(parent,range,bright) local node=Instance.new("PointLight") node.Range,node.Brightness,node.Parent=range,bright,parent return node end
local function carries(name) local node=Instance.new("Motor6D") node.Name=name return node end

-- ---------- the sword
local function forge(rig,color)
	color=tint(color)
	local s=clamp(rig.Scale,.6,1.6)
	local model=Instance.new("Model")
	model.Name="Sword"
	local handle=Instance.new("Part")
	handle.Name,handle.Size,handle.Transparency="Handle",V(.2,.2,1)*s,1
	settle(handle,model)
	local glow
	if pieces.sword then
		for name,part in pairs(pieces.sword) do
			local piece=part:Clone()
			piece.Name,piece.Size,piece.CFrame=name,shapes[name].Size*s,C(shapes[name].At*s)
			glue(handle,settle(piece,model))
			if name=="sword-glow" then glow=piece end
		end
	else
		local function block(name,size,place,material,shade) local piece=Instance.new("Part") piece.Name,piece.Size,piece.CFrame,piece.Material,piece.Color=name,size*s,C(place*s),material,shade return glue(handle,settle(piece,model)) end
		block("dark",V(.2,.22,1),V(),Enum.Material.SmoothPlastic,Color3.fromRGB(60,32,24))
		block("gold",V(.24,1.3,.2),V(0,0,-.6),Enum.Material.Metal,Color3.fromRGB(232,174,74))
		block("steel",V(.13,.46,3.8),V(0,0,-2.6),Enum.Material.Metal,Color3.fromRGB(206,216,232))
		glow=block("glow",V(.16,.08,3.4),V(0,0,-2.5),Enum.Material.Neon,color)
	end
	local function spot(z,y) local node=Instance.new("Attachment") node.Position=V(0,y or 0,z)*s node.Parent=handle return node end
	local function ribbon(a,b,life,clear,narrow)
		local trail=Instance.new("Trail")
		trail.Attachment0,trail.Attachment1=a,b
		trail.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,clear),NumberSequenceKeypoint.new(.35,clear+(1-clear)*.45),NumberSequenceKeypoint.new(1,1)})
		trail.WidthScale=NumberSequence.new(1,narrow)
		trail.Lifetime,trail.LightEmission,trail.MinLength,trail.FaceCamera,trail.Enabled=life,1,.02,false,false
		trail.Parent=handle
		return trail
	end
	local trail,edge=ribbon(spot(-4.5),spot(-1.3),.24,assets.sweep and .12 or .55,.55),ribbon(spot(-4.52),spot(-4.36),.3,.35,.4)
	if assets.sweep then trail.Texture,trail.TextureMode=assets.sweep,Enum.TextureMode.Stretch end
	local lamp=light(glow,8,.8)
	model.PrimaryPart=handle
	local hand=rig.Hand
	local palm=hand:FindFirstChild("RightGripAttachment")
	local joint=carries("SwordGrip")
	local grip={Model=model,Joint=joint,Handle=handle,Plain=pieces.sword==nil,Trail={},
		Palm=rig.Kind=="R15" and C(palm and palm.Position or V(0,-.15*s,0)) or C(0,-hand.Size.Y*.5+.12,0),Last=CFrame.Angles(rad(-34),0,0)}
	setmetatable(grip.Trail,{__newindex=function(_,key,value) if key=="Enabled" then trail.Enabled,edge.Enabled=value,value end end})
	function grip:Paint(value)
		value=tint(value)
		glow.Color,lamp.Color=value,value
		trail.Color=ColorSequence.new(value:Lerp(Color3.new(1,1,1),.25),value)
		edge.Color=ColorSequence.new(Color3.new(1,1,1),value:Lerp(Color3.new(1,1,1),.4))
	end
	function grip:Put(where)
		self.InHand=where=="hand"
		joint.Part0=self.InHand and hand or rig.Torso
		-- On the back it lies flat, and the handle looks over the right shoulder.
		if not self.InHand then joint.C0=C(.55*s,.95*s,rig.Torso.Size.Z*.5+.2*s)*CFrame.Angles(0,0,rad(-34))*CFrame.Angles(rad(-90),0,0)*CFrame.Angles(0,0,rad(90))
		else joint.C0=self.Palm*self.Last end
	end
	grip:Paint(color)
	joint.Part1=handle
	grip:Put("back")
	model.Parent=rig.Model
	joint.Parent=handle
	return grip
end
kit.Forge=forge

-- ---------- the gun
local K=.85
local bench={Muzzle=V(0,.442,-2.765)*K,Port=V(.13,.46,-.3)*K,Right=V(0,-.07,.06)*K,Left=V(0,.15,-.98)*K,Lens={V(0,.773,-.427)*K,V(0,.773,.045)*K}}
local function build(rig)
	local s=clamp(rig.Scale,.6,1.6)
	local model=Instance.new("Model")
	model.Name="Rifle"
	local handle=Instance.new("Part")
	handle.Name,handle.Size,handle.Transparency="Handle",V(.2,.3,.6)*s,1
	settle(handle,model)
	local gun={Model=model,Handle=handle,Size=s,Ammo=30,Full=30,Plain=pieces.rifle==nil,Kick={0,0,0,0,0,0},Moving={},
		Muzzle=C(bench.Muzzle*s),Port=C(bench.Port*s),RightAt=C(bench.Right*s),LeftAt=C(bench.Left*s)}
	if pieces.rifle then
		for name,part in pairs(pieces.rifle) do
			local piece=part:Clone()
			piece.Name,piece.Size=name,shapes[name].Size*K*s
			local place=C(shapes[name].At*K*s)
			piece.CFrame=place
			settle(piece,model)
			if name=="rifle-body" then glue(handle,piece)
			else
				local joint=carries(name)
				joint.Part0,joint.Part1,joint.C0,joint.Parent=handle,piece,place,piece
				gun.Moving[name:sub(7)]={Joint=joint,Home=place,Part=piece}
			end
		end
		for _,place in ipairs(bench.Lens) do
			local glass=Instance.new("Part")
			glass.Name,glass.Shape,glass.Size,glass.CFrame="Lens",Enum.PartType.Cylinder,V(.02,.19,.19)*s,C(place*s)*CFrame.Angles(0,math.pi/2,0)
			glass.Material,glass.Color,glass.Transparency,glass.Reflectance=Enum.Material.Glass,Color3.fromRGB(70,140,170),.3,.25
			glue(handle,settle(glass,model))
		end
	else
		local function block(size,place,shade) local piece=Instance.new("Part") piece.Size,piece.CFrame,piece.Material,piece.Color=size*s,C(place*s),Enum.Material.Metal,shade return glue(handle,settle(piece,model)) end
		local dark,tan=Color3.fromRGB(46,48,54),Color3.fromRGB(170,146,108)
		block(V(.22,.3,1),V(0,.36,-.1),dark) block(V(.2,.24,1.2),V(0,.38,-1.15),dark) block(V(.08,.08,.7),V(0,.38,-2),dark) block(V(.18,.5,.24),V(0,-.05,.06),tan) block(V(.16,.7,.26),V(0,-.15,-.42),tan) block(V(.2,.4,.8),V(0,.28,.75),tan) block(V(.18,.2,.44),V(0,.66,-.16),dark)
	end
	local joint=carries("GunMount")
	gun.Joint=joint
	gun.Back=C(.1*s,.1*s,rig.Torso.Size.Z*.5+.2*s)*CFrame.Angles(0,0,rad(32))*CFrame.fromMatrix(V(),V(0,0,1),V(1,0,0),V(0,1,0))
	gun.Last=gun.Back
	function gun:Put(where)
		self.InHand=where=="hand"
		if not self.InHand then self.Last=self.Back joint.C0=self.Back end
	end
	function gun:Show(name,on) local item=self.Moving[name] if item then item.Part.Transparency=on and 0 or 1 end end
	-- The flash stands in front of the barrel and turns a little for every shot.
	local tip=Instance.new("Attachment")
	tip.CFrame,tip.Parent=gun.Muzzle,handle
	gun.Tip=tip
	local lamp=light(tip,14,0)
	lamp.Color=Color3.fromRGB(255,190,96)
	gun.Lamp=lamp
	local smoke=Instance.new("ParticleEmitter")
	smoke.Texture,smoke.Rate,smoke.LightInfluence="rbxasset://textures/particles/smoke_main.dds",0,1
	smoke.Color=ColorSequence.new(Color3.fromRGB(200,200,205))
	smoke.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.15),NumberSequenceKeypoint.new(1,1.5)})
	smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.72),NumberSequenceKeypoint.new(1,1)})
	smoke.Lifetime,smoke.Speed,smoke.SpreadAngle,smoke.Drag,smoke.Acceleration,smoke.RotSpeed,smoke.Rotation=NumberRange.new(.5,1.1),NumberRange.new(3,7),Vector2.new(14,14),4,V(0,1.6,0),NumberRange.new(-60,60),NumberRange.new(0,360)
	smoke.EmissionDirection=Enum.NormalId.Front
	smoke.Parent=tip
	gun.Smoke=smoke
	joint.Part0,joint.Part1=rig.Torso,handle
	model.PrimaryPart=handle
	gun:Put("back")
	model.Parent=rig.Model
	joint.Parent=handle
	return gun
end
kit.Arm=build

-- ---------- sounds and effects
local waves={slash="rbxasset://sounds/swordslash.wav",lunge="rbxasset://sounds/swordlunge.wav",heavy="rbxasset://sounds/swordslash.wav",unsheath="rbxasset://sounds/unsheath.wav",sheath="rbxasset://sounds/unsheath.wav",boom="rbxasset://sounds/collide.wav",slam="rbxasset://sounds/collide.wav",clash="rbxasset://sounds/metal.mp3",jump="rbxasset://sounds/action_jump.mp3",stomp="rbxasset://sounds/action_jump_land.mp3",
	["mag-in"]="rbxasset://sounds/metal.mp3",["mag-out"]="rbxasset://sounds/metal.mp3",bolt="rbxasset://sounds/metal.mp3",shot="rbxasset://sounds/collide.wav"}
local loud={shot=1.5,boom=1.4,slam=1.6,heavy=1.9,slash=1.5,lunge=1.5,unsheath=1.3,sheath=1.3,jump=.5,stomp=.8,raise=.9,shell=.5,hit=.7,dry=1,clash=1.3,["mag-in"]=1.7,["mag-out"]=1.6,bolt=1.8}
local function sound(me,name,place)
	local volume=me:Ask("Volume",.45)
	if not volume or volume<=0 then return end
	local list=assets[name]
	local id=list and list[math.random(1,#list)] or waves[name]
	if not id then return end
	-- A few of each, so that a shot does not cut off the one before.
	local pool=me.Sounds[name]
	if not pool then pool={At=0} me.Sounds[name]=pool end
	pool.At=pool.At%(name=="shot" and 5 or 2)+1
	local node=pool[pool.At]
	if not node then
		node=Instance.new("Sound")
		node.Name,node.RollOffMaxDistance,node.RollOffMinDistance="Gen1"..name,name=="shot" and 260 or 80,name=="shot" and 14 or 8
		pool[pool.At]=node
	end
	if node.SoundId~=id then node.SoundId=id end
	node.Parent=place or me.Rig.Root
	node.Volume=volume*(loud[name] or .8)
	node.PlaybackSpeed=(name=="boom" and not list and .6 or name=="heavy" and not list and .8 or 1)*(.95+math.random()*.1)
	node.TimePosition=0
	node:Play()
end
local function scrap(node,after) task.delay(after,function() node:Destroy() end) end
local function yard(me)
	if not (me.Yard and me.Yard.Parent) then me.Yard=Instance.new("Folder") me.Yard.Name="Gen1Effects" me.Yard:SetAttribute("XLQPCompanion",true) me.Yard.Parent=workspace end
	return me.Yard
end
local function loose(me,size,place,color,material)
	local part=Instance.new("Part")
	part.Anchored,part.CanCollide,part.CanQuery,part.CanTouch,part.CastShadow=true,false,false,false,false
	part.Size,part.CFrame,part.Color,part.Material=size,place,color,material or Enum.Material.Neon
	part:SetAttribute("XLQPCompanion",true)
	part.Parent=yard(me)
	return part
end
local function seeing(me)
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances=me:Ignored()
	return params
end
local function ground(me,place)
	local hit=workspace:Raycast(place+V(0,2,0),V(0,-14,0),seeing(me))
	return hit and hit.Position or place-V(0,3*me.Rig.Scale,0),hit and hit.Instance or nil
end
local function fade(...) local list={} for index,entry in ipairs({...}) do list[index]=NumberSequenceKeypoint.new(entry[1],entry[2]) end return NumberSequence.new(list) end
local function burst(me,place,facts,count,life)
	local spot=loose(me,V(.1,.1,.1),place,Color3.new())
	spot.Transparency=1
	local node=Instance.new("ParticleEmitter")
	node.Rate,node.Enabled=0,false
	for key,value in pairs(facts) do node[key]=value end
	node.Parent=spot
	node:Emit(count)
	scrap(spot,life or 1.4)
	return spot
end
local effects={}
function effects.ring(me,far)
	local rig,color=me.Rig,tint(me:Ask("Color","blue"))
	local middle=ground(me,(rig.Root.CFrame*C(0,0,-(far or 3))).Position)
	for index=1,2 do
		task.delay((index-1)*.08,function()
			local ring=loose(me,V(.12,2,2),C(middle+V(0,.08*index,0))*CFrame.Angles(0,0,math.pi/2),color)
			ring.Shape=Enum.PartType.Cylinder
			ring.Transparency=.35
			tweens:Create(ring,TweenInfo.new(.5,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=V(.02,13-index*3,13-index*3),Transparency=1}):Play()
			scrap(ring,.55)
		end)
	end
end
function effects.sparks(me,far,high)
	local rig,color=me.Rig,tint(me:Ask("Color","blue"))
	local place=high and (rig.Root.CFrame*C(0,high,-(far or 3))).Position or ground(me,(rig.Root.CFrame*C(0,0,-(far or 3))).Position)+V(0,.2,0)
	burst(me,C(place),{Texture="rbxasset://textures/particles/sparkles_main.dds",Color=ColorSequence.new(Color3.new(1,1,1),color),Size=fade({0,.5},{1,0}),Lifetime=NumberRange.new(.25,.6),Speed=NumberRange.new(9,20),SpreadAngle=Vector2.new(75,75),Acceleration=V(0,-34,0),LightEmission=1,Drag=2},26,.9)
end
function effects.dust(me,far)
	local middle,floor=ground(me,(me.Rig.Root.CFrame*C(0,0,-(far or 0))).Position)
	local shade=floor and floor:IsA("BasePart") and floor.Color:Lerp(Color3.fromRGB(190,186,180),.6) or Color3.fromRGB(190,186,180)
	for index=1,10 do
		local way=CFrame.Angles(0,index*math.pi/5,0)
		burst(me,C(middle+V(0,.25,0))*way,{Texture="rbxasset://textures/particles/smoke_main.dds",Color=ColorSequence.new(shade),Size=fade({0,.5},{1,2.6}),Transparency=fade({0,.62},{1,1}),Lifetime=NumberRange.new(.5,.9),Speed=NumberRange.new(9,13),SpreadAngle=Vector2.new(8,4),EmissionDirection=Enum.NormalId.Front,Drag=5,Acceleration=V(0,2,0),Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-40,40)},2,1)
	end
end
-- Cracks in the ground, and stones of that ground that jump up and sink again.
function effects.rocks(me,far)
	local middle,floor=ground(me,(me.Rig.Root.CFrame*C(0,0,-(far or 3))).Position)
	local shade,stuff=Color3.fromRGB(120,116,112),Enum.Material.Slate
	if floor and floor:IsA("BasePart") then shade,stuff=floor.Color,floor.Material end
	if assets.crack then
		local plate=loose(me,V(9,.02,9),C(middle+V(0,.03,0))*CFrame.Angles(0,math.random()*6.28,0),shade)
		plate.Transparency=1
		local mark=Instance.new("Decal")
		mark.Face,mark.Texture,mark.Parent=Enum.NormalId.Top,assets.crack,plate
		tweens:Create(mark,TweenInfo.new(1.2,Enum.EasingStyle.Quad,Enum.EasingDirection.In,0,false,2.4),{Transparency=1}):Play()
		scrap(plate,3.8)
	end
	for index=1,11 do
		local angle=index/11*math.pi*2+math.random()*.4
		local size=.35+math.random()*.55
		local spin=CFrame.Angles(math.random()*6,math.random()*6,math.random()*6)
		local foot=middle+V(math.cos(angle)*(2.2+math.random()*1.2),-size,math.sin(angle)*(2.2+math.random()*1.2))
		local stone=loose(me,V(size*1.3,size,size),C(foot)*spin,shade:Lerp(Color3.new(1,1,1),math.random()*.22),stuff)
		stone.CastShadow=true
		tweens:Create(stone,TweenInfo.new(.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{CFrame=C(foot+V(math.cos(angle)*.5,size*1.15,math.sin(angle)*.5))*spin*CFrame.Angles(.5,.3,.2)}):Play()
		task.delay(1.9+math.random()*.5,function() if stone.Parent then tweens:Create(stone,TweenInfo.new(.7,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{CFrame=stone.CFrame-V(0,size*2.2,0)}):Play() end end)
		scrap(stone,3.2)
	end
	effects.dust(me,far)
end
-- A bright crescent. It stands for a moment where the blade went, or flies off when it gets a speed.
local function crescent(me,place,wide,color,speed,life,turned)
	local part=loose(me,V(wide*2,.02,wide),place*C(0,0,-wide*.5),color)
	part.Transparency=1
	local shown={}
	for index,face in ipairs({Enum.NormalId.Top,Enum.NormalId.Bottom}) do
		local gui=Instance.new("SurfaceGui")
		gui.Face,gui.LightInfluence,gui.Brightness,gui.SizingMode,gui.PixelsPerStud=face,0,2.2,Enum.SurfaceGuiSizingMode.PixelsPerStud,50
		for layer=1,2 do
			local picture=Instance.new("ImageLabel")
			picture.BackgroundTransparency,picture.Size,picture.Image,picture.ImageColor3=1,UDim2.fromScale(1,1),assets.arc or "",layer==1 and color or color:Lerp(Color3.new(1,1,1),.8)
			picture.ImageTransparency=layer==1 and 0 or .35
			picture.ZIndex,picture.Parent=layer,gui
			if face==Enum.NormalId.Bottom then picture.Rotation=180 end
			shown[#shown+1]=picture
			tweens:Create(picture,TweenInfo.new(life,speed and Enum.EasingStyle.Quart or Enum.EasingStyle.Quad,speed and Enum.EasingDirection.In or Enum.EasingDirection.Out),{ImageTransparency=1}):Play()
		end
		gui.Parent=part
	end
	local lamp=light(part,13,2)
	lamp.Color=color
	tweens:Create(lamp,TweenInfo.new(life),{Brightness=0}):Play()
	local goal=part.CFrame
	if turned then goal=place*CFrame.Angles(0,rad(turned),0)*C(0,0,-wide*.5) elseif speed then goal*=C(0,0,-speed*life) else goal*=C(0,0,-.9) end
	tweens:Create(part,TweenInfo.new(life,turned and Enum.EasingStyle.Sine or speed and Enum.EasingStyle.Linear or Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{CFrame=goal,Size=speed and V(wide*2.5,.02,wide*1.25) or part.Size*V(1.1,1,1.1)}):Play()
	scrap(part,life+.05)
	return part
end
function effects.arc(me,tilt,wide) crescent(me,me.Rig.Root.CFrame*C(0,.3,-.6)*CFrame.Angles(0,0,rad(tilt or 0)),wide and 6.2 or 4.6,tint(me:Ask("Color","blue")),nil,.34) end
function effects.wave(me) local color=tint(me:Ask("Color","blue")) for index=0,1 do task.delay(index*.05,function() crescent(me,me.Rig.Root.CFrame*C(0,.3,-1-index*1.2)*CFrame.Angles(0,0,rad(8-index*16)),4.4,color,70,.85) end) end end
function effects.wind(me) crescent(me,me.Rig.Root.CFrame*C(0,-.5+math.random()*1.2,0)*CFrame.Angles(rad(math.random(-12,12)),math.random()*6.28,rad(math.random(-12,12))),5.2,tint(me:Ask("Color","blue")),nil,.36,210) end
function effects.gather(me)
	local grip=me.Rig.Grip
	if not grip then return end
	local color=tint(me:Ask("Color","blue"))
	local node=Instance.new("ParticleEmitter")
	node.Texture,node.Color,node.Size,node.Lifetime,node.Speed,node.LightEmission,node.Rate,node.SpreadAngle="rbxasset://textures/particles/sparkles_main.dds",ColorSequence.new(Color3.new(1,1,1),color),fade({0,.34},{1,0}),NumberRange.new(.2,.4),NumberRange.new(1,3),1,160,Vector2.new(180,180)
	node.Parent=grip.Model:FindFirstChild("sword-glow") or grip.Handle
	task.delay(.42,function() node.Enabled=false end)
	scrap(node,1)
end
-- A small sign that floats up from the head.
local function sign(me,word,color,size)
	local head=me.Model:FindFirstChild("Head")
	if not head then return end
	local board=Instance.new("BillboardGui")
	board.Name,board.Size,board.StudsOffsetWorldSpace,board.LightInfluence="Gen1Sign",UDim2.fromScale(size or 1.1,size or 1.1),V((math.random()-.5)*.8,1.1,0),0
	local text=Instance.new("TextLabel")
	text.BackgroundTransparency,text.Size,text.Text,text.TextScaled,text.Font=1,UDim2.fromScale(1,1),word,true,Enum.Font.GothamBold
	text.TextColor3,text.TextStrokeTransparency=color,.6
	text.Parent=board
	board.Parent=head
	tweens:Create(board,TweenInfo.new(1.7,Enum.EasingStyle.Sine,Enum.EasingDirection.Out),{StudsOffsetWorldSpace=V(.3+math.random()*.6,3.2,0),Size=UDim2.fromScale((size or 1.1)*1.5,(size or 1.1)*1.5)}):Play()
	tweens:Create(text,TweenInfo.new(1.7,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{TextTransparency=1,TextStrokeTransparency=1}):Play()
	scrap(board,1.75)
end
function effects.love(me) for index=1,3 do task.delay(index*.12,function() sign(me,"♥",Color3.fromRGB(255,84,130),.8+math.random()*.4) end) end end
-- Things that go on for as long as a move does.
local long={
	zzz={1.1,function(me) sign(me,"z",Color3.new(1,1,1)) end},
	stars={.5,function(me) sign(me,"★",Color3.fromRGB(255,222,92),.7) end},
	drops={.16,function(me)
		local head=me.Model:FindFirstChild("Head")
		if not head then return end
		burst(me,head.CFrame*C((math.random()<.5 and -1 or 1)*.28,-.05,-.55),{Texture="rbxasset://textures/particles/sparkles_main.dds",Color=ColorSequence.new(Color3.fromRGB(130,200,255)),Size=fade({0,.22},{1,.1}),Lifetime=NumberRange.new(.5,.7),Speed=NumberRange.new(2,3),SpreadAngle=Vector2.new(20,20),EmissionDirection=Enum.NormalId.Front,Acceleration=V(0,-22,0),LightEmission=.3},2,.9)
	end},
	aura={.045,function(me)
		local color=tint(me:Ask("Color","blue"))
		local floor=ground(me,me.Root.Position)
		local angle=math.random()*6.28
		burst(me,C(floor+V(math.cos(angle)*1.9,.2,math.sin(angle)*1.9)),{Texture=assets.flame or "rbxasset://textures/particles/fire_main.dds",Color=ColorSequence.new(color:Lerp(Color3.new(1,1,1),.55),color),Size=fade({0,1.5},{.3,2.4},{1,.3}),Transparency=fade({0,1},{.12,.35},{1,1}),Lifetime=NumberRange.new(.55,.85),Speed=NumberRange.new(8,13),SpreadAngle=Vector2.new(5,5),LightEmission=.9,LightInfluence=0,Rotation=NumberRange.new(-12,12),ZOffset=-.5},2,1)
		if math.random()<.35 then burst(me,C(floor+V((math.random()-.5)*4,.2,(math.random()-.5)*4)),{Texture="rbxasset://textures/particles/sparkles_main.dds",Color=ColorSequence.new(Color3.new(1,1,1),color),Size=fade({0,.3},{1,0}),Lifetime=NumberRange.new(.6,1),Speed=NumberRange.new(10,18),SpreadAngle=Vector2.new(4,4),LightEmission=1},2,1.1) end
		if not (me.Glow and me.Glow.Parent) then me.Glow=light(me.Root,14,1.6) me.Glow.Color=color task.spawn(function() local node=me.Glow while node.Parent and me.Name=="aura" do node.Brightness=1.5+math.random() task.wait(.06) end node:Destroy() end) end
	end},
}

-- ---------- shooting
-- One shot: flash, light, smoke, a casing, the bullet on its way and what it does where it lands.
local function spend(me,part,place,speed,spin,life,noise) part.CFrame=place me.Bits[#me.Bits+1]={Part=part,Speed=speed,Spin=spin,Ends=os.clock()+life,Noise=noise,Floor=true} if #me.Bits>48 then local old=table.remove(me.Bits,1) old.Part:Destroy() end end
local function land(me,hit,way)
	local part,place,normal=hit.Instance,hit.Position,hit.Normal
	local owner=part:FindFirstAncestorOfClass("Model")
	local alive=owner and owner:FindFirstChildOfClass("Humanoid")~=nil
	local out=CFrame.lookAt(place,place+normal)
	local shade=part:IsA("BasePart") and part.Color or Color3.fromRGB(150,146,140)
	burst(me,out,{Texture="rbxasset://textures/particles/smoke_main.dds",Color=ColorSequence.new(shade:Lerp(Color3.fromRGB(200,198,192),.55)),Size=fade({0,.3},{1,1.7}),Transparency=fade({0,.5},{1,1}),Lifetime=NumberRange.new(.35,.7),Speed=NumberRange.new(4,9),SpreadAngle=Vector2.new(24,24),EmissionDirection=Enum.NormalId.Front,Drag=5,Rotation=NumberRange.new(0,360)},5,.9)
	if not alive then
		burst(me,out,{Texture="rbxasset://textures/particles/sparkles_main.dds",Color=ColorSequence.new(Color3.fromRGB(255,240,200),Color3.fromRGB(255,150,50)),Size=fade({0,.2},{1,0}),Lifetime=NumberRange.new(.12,.35),Speed=NumberRange.new(10,26),SpreadAngle=Vector2.new(60,60),EmissionDirection=Enum.NormalId.Front,Acceleration=V(0,-40,0),LightEmission=1},9,.5)
		if assets.hole and part:IsA("BasePart") and part.Transparency<.9 and part.Anchored then
			local plate=loose(me,V(.34,.34,.02),CFrame.lookAt(place+normal*.02,place+normal*2)*CFrame.Angles(0,0,math.random()*6.28),shade)
			plate.Transparency=1
			local mark=Instance.new("Decal")
			mark.Face,mark.Texture,mark.Parent=Enum.NormalId.Front,assets.hole,plate
			me.Holes[#me.Holes+1]=plate
			if #me.Holes>40 then table.remove(me.Holes,1):Destroy() end
			task.delay(9,function() if plate.Parent then tweens:Create(mark,TweenInfo.new(1.5),{Transparency=1}):Play() task.wait(1.6) local at=table.find(me.Holes,plate) if at then table.remove(me.Holes,at) end plate:Destroy() end end)
		end
	end
	local spot=loose(me,V(.1,.1,.1),C(place),shade)
	spot.Transparency=1
	sound(me,"hit",spot)
	task.delay(.8,function() for _,node in ipairs(spot:GetChildren()) do if node:IsA("Sound") then node.Parent=me.Rig.Root end end spot:Destroy() end)
	local told=me.Options.Hit
	if told then task.spawn(told,{Instance=part,Position=place,Normal=normal,Model=alive and owner or nil,Way=way}) end
end
local function shoot(me)
	local gun=me.Rig.Gun
	if not gun then return end
	if gun.Ammo<=0 then sound(me,"dry") me.Dry=true return end
	gun.Ammo-=1
	if gun.Ammo==0 then me.Dry=true end
	sound(me,"shot")
	local kick=gun.Kick
	kick[4]+=3.1 kick[5]+=rad(118+math.random()*46) kick[6]+=rad(math.random(-46,46))
	gun.Bolt=0
	local from=gun.Handle.CFrame*gun.Muzzle
	local way=from.LookVector
	local aim=me:Target()
	if aim then local straight=(aim-from.Position).Unit if straight:Dot(way)>.94 then way=straight end end
	local wild=rad(me.Name=="full auto" and .9 or me.Name=="hip fire" and 1.6 or .3)
	way=(CFrame.lookAt(V(),way)*CFrame.Angles((math.random()-.5)*2*wild,(math.random()-.5)*2*wild,0)).LookVector
	-- flash
	gun.Lamp.Brightness=5
	gun.Shine=os.clock()+.05
	gun.Smoke:Emit(3)
	local board=Instance.new("BillboardGui")
	board.Size,board.LightInfluence,board.StudsOffsetWorldSpace,board.Adornee=UDim2.fromScale(1.5+math.random()*.8,1.5+math.random()*.8),0,V(),gun.Tip
	local picture=Instance.new("ImageLabel")
	picture.BackgroundTransparency,picture.Size,picture.Rotation,picture.Image=1,UDim2.fromScale(1,1),math.random(0,359),assets.flash or "rbxasset://textures/particles/sparkles_main.dds"
	picture.Parent=board
	board.Parent=gun.Tip
	scrap(board,.045)
	-- casing
	local shell=loose(me,V(.17,.055,.055)*gun.Size,from,Color3.fromRGB(214,160,70),Enum.Material.Metal)
	shell.Shape,shell.Reflectance=Enum.PartType.Cylinder,.2
	local side=gun.Handle.CFrame
	spend(me,shell,side*gun.Port*CFrame.Angles(0,math.pi/2,0),side.RightVector*(7+math.random()*3)+side.UpVector*(5+math.random()*3)-side.LookVector*(1+math.random()*2)+me.Root.AssemblyLinearVelocity,V(math.random(-20,20),math.random(-30,30),math.random(-20,20)),4,"shell")
	-- bullet
	local hit=workspace:Raycast(from.Position,way*700,seeing(me))
	local far=hit and hit.Distance or 700
	local round=loose(me,V(.05,.05,1),from,Color3.fromRGB(255,214,140))
	round.Transparency=.15
	me.Rounds[#me.Rounds+1]={Part=round,From=from.Position,Way=way,Far=far,At=0,Hit=hit}
end
-- Casings that fall, the bullets in the air and the kick of the gun, once a frame.
local function carry(me,dt)
	local now=os.clock()
	for index=#me.Rounds,1,-1 do
		local round=me.Rounds[index]
		round.At+=900*dt
		local front=math.min(round.At,round.Far)
		local back=math.max(0,front-math.min(14,round.Far))
		if round.At>=round.Far+14 or front-back<.05 and round.At>1 then round.Part:Destroy() table.remove(me.Rounds,index)
		else round.Part.Size=V(.05,.05,math.max(.05,front-back)) round.Part.CFrame=CFrame.lookAt(round.From+round.Way*(front+back)/2,round.From+round.Way*(round.Far+50)) end
		if round.At>=round.Far and not round.Done then round.Done=true if round.Hit then land(me,round.Hit,round.Way) end end
	end
	for index=#me.Bits,1,-1 do
		local bit=me.Bits[index]
		if now>bit.Ends or not bit.Part.Parent then bit.Part:Destroy() table.remove(me.Bits,index)
		elseif not bit.Rest then
			bit.Speed+=V(0,-workspace.Gravity*.45*dt,0)
			local go=bit.Speed*dt
			local hit=go.Magnitude>.001 and workspace:Raycast(bit.Part.Position,go+go.Unit*.06,seeing(me))
			if hit and hit.Instance.CanCollide then
				local into=bit.Speed:Dot(hit.Normal)
				if bit.Noise and into<-4 then sound(me,bit.Noise) end
				bit.Speed=(bit.Speed-hit.Normal*into*1.36)*.55
				bit.Spin*=.6
				if bit.Speed.Magnitude<1.6 and hit.Normal.Y>.6 then
					bit.Rest=true
					local flat=bit.Part.CFrame.RightVector*V(1,0,1)
					bit.Part.CFrame=CFrame.lookAt(hit.Position+V(0,bit.Part.Size.Z*.5+.01,0),hit.Position+V(0,bit.Part.Size.Z*.5+.01,0)+(flat.Magnitude>.1 and flat.Unit or V(1,0,0)))*CFrame.Angles(0,math.pi/2,0)
				end
			else bit.Part.CFrame=bit.Part.CFrame*CFrame.Angles(bit.Spin.X*dt,bit.Spin.Y*dt,bit.Spin.Z*dt)+go end
		end
	end
	local gun=me.Rig.Gun
	if gun then
		local kick=gun.Kick
		for _=1,2 do
			local h=dt*.5
			for part=1,3 do kick[part+3]+=(-(part==1 and 340 or 260)*kick[part]-(part==1 and 26 or 22)*kick[part+3])*h kick[part]+=kick[part+3]*h end
		end
		if gun.Shine and now>gun.Shine then gun.Shine=nil gun.Lamp.Brightness=0 end
		local bolt=gun.Moving.bolt
		if bolt then
			local open=0
			if gun.Bolt then gun.Bolt+=dt open=gun.Bolt<.03 and gun.Bolt/.03 or gun.Bolt<.075 and 1-(gun.Bolt-.03)/.045 or 0 if gun.Bolt>.075 then gun.Bolt=nil end end
			local pull=gun.Pull or 0
			bolt.Joint.C0=bolt.Home*C(0,0,.2*gun.Size*math.max(open,pull,gun.Ammo==0 and .9 or 0))
			local charge=gun.Moving.charge
			if charge then charge.Joint.C0=charge.Home*C(0,0,.2*gun.Size*pull) end
		end
	end
end
-- The magazine: out of the gun onto the floor, a fresh one in the left hand, and in.
local function handle(me,what)
	local gun=me.Rig.Gun
	local mag=gun and gun.Moving.mag
	if what=="in" then
		gun.Ammo=gun.Full me.Dry=nil
		if me.Fresh then me.Fresh:Destroy() me.Fresh=nil end
		gun:Show("mag",true)
		return
	end
	if not mag then return end
	if what=="out" then
		local old=mag.Part:Clone()
		for _,node in ipairs(old:GetChildren()) do if node:IsA("JointInstance") or node:IsA("WeldConstraint") then node:Destroy() end end
		old.Anchored,old.Name=true,"Magazine"
		old.Parent=yard(me)
		spend(me,old,mag.Part.CFrame,-mag.Part.CFrame.UpVector*6+me.Root.AssemblyLinearVelocity,V(2.4,0,1.2),7)
		gun:Show("mag",false)
	else
		local hand=me.Model:FindFirstChild("LeftHand") or me.Model:FindFirstChild("Left Arm")
		if not hand then return end
		local new=mag.Part:Clone()
		for _,node in ipairs(new:GetChildren()) do if node:IsA("JointInstance") or node:IsA("WeldConstraint") then node:Destroy() end end
		new.Transparency,new.Anchored,new.Name=0,false,"Fresh"
		new.Parent=me.Model
		local joint=carries("FreshMag")
		joint.Part0,joint.Part1=hand,new
		joint.C0=C(0,me.Rig.Kind=="R15" and -.1 or -hand.Size.Y*.5,0)*CFrame.Angles(rad(-90),0,0)*C(0,.35*gun.Size,0)
		joint.Parent=new
		if me.Fresh then me.Fresh:Destroy() end
		me.Fresh=new
	end
end

-- ---------- somebody who moves
local Actor={}
Actor.__index=Actor
-- options, all of them optional: Volume (0 to 1), Color of the sword (a name or a Color3), Idle (small moves while standing),
-- Aim (where the gun points: a part, a model or a place), Hit (called with what a bullet met), Look (a part the head turns to), Ignore (instances the floor and wall checks skip), Manual (you call actor:Step(dt) yourself). Each may be a function.
function kit.new(model,options)
	local rig=kit.Body(model)
	if not rig then return nil,"This is not an R6 or R15 character." end
	kit.Prepare()
	local me=setmetatable({Rig=rig,Model=model,Humanoid=rig.Humanoid,Root=rig.Root,Options=options or {},Sounds={},Queue={},Loaded={},Bits={},Rounds={},Holes={},Quiet=os.clock()},Actor)
	if not me:Ask("Manual") then
		me.Link=run.Stepped:Connect(function(_,dt)
			local ok,problem=pcall(me.Step,me,dt)
			if not ok then me:Destroy() warn("[Gen1 moves] "..tostring(problem)) end
		end)
	end
	return me
end
function Actor:Ask(name,other)
	local value=self.Options[name]
	if type(value)=="function" then value=value() end
	if value==nil then return other end
	return value
end
function Actor:Ignored()
	local list={self.Model,self.Yard}
	if not self.Yard then list={self.Model} end
	for _,item in ipairs(self:Ask("Ignore",{})) do list[#list+1]=item end
	return list
end
function Actor:Destroy()
	if self.Link then self.Link:Disconnect() self.Link=nil end
	for _,track in pairs(self.Loaded) do pcall(function() track:Stop(0) track:Destroy() end) end
	for _,pool in pairs(self.Sounds) do for _,node in pairs(pool) do if typeof(node)=="Instance" then node:Destroy() end end end
	if self.Rig.Grip then self.Rig.Grip.Model:Destroy() self.Rig.Grip=nil end
	if self.Rig.Gun then self.Rig.Gun.Model:Destroy() self.Rig.Gun=nil end
	if self.Fresh then self.Fresh:Destroy() self.Fresh=nil end
	if self.Yard then self.Yard:Destroy() self.Yard=nil end
	pcall(function() for _,joint in pairs(self.Rig.Joints) do if joint.Wrote then joint.Object.Transform=joint.Base end end end)
end
function Actor:Hush() if self.Track then self.Track:Stop(.2) self.Track=nil end end
-- Back to walking and standing, or to holding the sword.
function Actor:Rest(fade)
	self.Name,self.Until=nil,nil
	self:Hush()
	local grip=self.Rig.Grip
	if grip then grip.Trail.Enabled=false end
	local gun=self.Rig.Gun
	self.Rig:Switch(grip and grip.InHand and moves.hold or gun and gun.InHand and moves["gun hold"] or nil,fade or .22)
end
-- What the gun is pointed at, as a place, or nil for straight ahead.
function Actor:Target()
	local aim=self.At
	if aim==nil then aim=self:Ask("Aim") end
	if typeof(aim)=="Instance" then
		if aim:IsA("Model") then aim=aim:FindFirstChild("UpperTorso") or aim:FindFirstChild("Torso") or aim:FindFirstChild("HumanoidRootPart") or aim.PrimaryPart end
		if not aim or not aim.Parent then self.At=nil return nil end
		return aim.Position
	end
	return typeof(aim)=="Vector3" and aim or nil
end
function Actor:Next()
	-- Empty: a new magazine before anything else, unless the gun goes away now.
	if self.Dry and self:HasGun() and self.Name~="reload" and not (self.Queue[1] and not (moves[self.Queue[1].Name] and moves[self.Queue[1].Name].gun)) then
		if not (self.Queue[1] and self.Queue[1].Name=="reload") then table.insert(self.Queue,1,{Name="reload"}) end
	end
	local step=table.remove(self.Queue,1)
	if step then self:Begin(step,.09) else self:Rest() end
end
function Actor:Begin(step,fade)
	local name=step.Name
	self.Name,self.Until,self.Mood=name,nil,step.Mood
	self.Quiet=os.clock()
	self:Hush()
	local rig=self.Rig
	if rig.Grip then rig.Grip.Trail.Enabled=false end
	if step.Track then
		local track=self.Loaded[step.Track]
		if not track then
			local animation=Instance.new("Animation")
			animation.AnimationId="rbxassetid://"..step.Track
			local animator=self.Humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator",self.Humanoid)
			local ok,made=pcall(animator.LoadAnimation,animator,animation)
			if not ok then self:Next() return end
			track=made
			track.Priority=Enum.AnimationPriority.Action3
			self.Loaded[step.Track]=track
		end
		track.Looped=step.Loop==true
		rig:Switch(nil,.15)
		track:Play(.15)
		self.Track,self.TrackAt=track,os.clock()
		if step.Loop then self.Until=os.clock()+(step.Seconds or 20) end
		return
	end
	local move=moves[name]
	if move.sword and not rig.Grip then rig.Grip=forge(rig,self:Ask("Color","blue")) end
	if move.gun and not rig.Gun then rig.Gun=build(rig) end
	local function first(other) table.insert(self.Queue,1,step) return self:Begin({Name=other},.11) end
	-- One thing in the hands at a time.
	local blade,rifle=rig.Grip and rig.Grip.InHand,rig.Gun and rig.Gun.InHand
	local hands=move.low or move.full or move.keys[1].rhand~=nil or move.keys[1].rs~=nil
	if rifle and (move.sword or not move.gun and hands) then return first("holster") end
	if blade and (move.gun or not move.sword and (move.low or move.full and move.loop or move.keys[1].rhand)) then return first("sheathe") end
	if move.sword and name~="draw" and not blade then return first("draw") end
	if move.gun and name~="draw gun" and not rifle then return first("draw gun") end
	if name=="draw gun" then rig.Gun.From=nil end
	rig:Switch(move,fade or .14)
	if move.loop then self.Until=os.clock()+(step.Seconds or (move.low and 600 or 20)) end
end
function Actor:Busy() return self.Name~=nil and (self.Track~=nil or moves[self.Name]~=nil and moves[self.Name].full==true) end
function Actor:HasSword() local grip=self.Rig.Grip return grip~=nil and grip.InHand==true end
function Actor:HasGun() local gun=self.Rig.Gun return gun~=nil and gun.InHand==true end
function Actor:Ammo() local gun=self.Rig.Gun return gun and gun.Ammo or 0,gun and gun.Full or 30 end
function Actor:Paint(color) if self.Rig.Grip then self.Rig.Grip:Paint(color) end end
-- One frame.
function Actor:Step(dt)
	local rig=self.Rig
	if not rig.Root.Parent then return end
	dt=math.min(dt,.1)
	-- The real sword is here: it takes the place of the simple one.
	if rig.Grip and rig.Grip.Plain and pieces.sword then
		local where=rig.Grip.InHand and "hand" or "back"
		rig.Grip.Model:Destroy()
		rig.Grip=forge(rig,self:Ask("Color","blue"))
		rig.Grip:Put(where)
	end
	if rig.Gun and rig.Gun.Plain and pieces.rifle then
		local old=rig.Gun
		old.Model:Destroy()
		rig.Gun=build(rig)
		rig.Gun.Ammo=old.Ammo
		if old.InHand then rig.Gun:Put("hand") rig.Gun.Last=old.Last end
	end
	carry(self,dt)
	-- MoveTo leaves MoveDirection at zero, so the speed tells.
	local pace=rig.Root.AssemblyLinearVelocity
	local moving=pace.X*pace.X+pace.Z*pace.Z>.8
	self.Moving=moving
	local playing=rig.Now and rig.Now.Move
	if playing and playing.gun then
		local target=self:Target()
		rig.Sight=target or (rig.Root.CFrame*C(0,.7*rig.Scale,-140)).Position
		-- It turns to what it shoots at.
		if target and not moving and playing.fire or target and not moving and self.Name=="aim" then
			local flat=V(target.X-rig.Root.Position.X,0,target.Z-rig.Root.Position.Z)
			if flat.Magnitude>2 and rig.Root.CFrame.LookVector:Dot(flat.Unit)<.998 then rig.Root.CFrame=rig.Root.CFrame:Lerp(CFrame.lookAt(rig.Root.Position,rig.Root.Position+flat),1-math.exp(-dt*16)) end
		end
	end
	local face=self:Ask("Look")
	local aim=none
	if face and not self.Track then
		local seen=rig.Root.CFrame:PointToObjectSpace(face.Position)
		local flat=math.sqrt(seen.X*seen.X+seen.Z*seen.Z)
		if flat>1.5 and flat<45 then
			local yaw=math.atan2(-seen.X,-seen.Z)
			if math.abs(yaw)<rad(105) then aim=CFrame.fromEulerAnglesYXZ(clamp(math.atan2(seen.Y-1.5*rig.Scale,flat),rad(-25),rad(30)),clamp(yaw,rad(-62),rad(62)),0) end
		end
	end
	if face or rig.Gaze then rig.Gaze=(rig.Gaze or none):Lerp(aim,1-math.exp(-dt*7)) end
	local now=rig:Step(dt)
	if self.Track then
		if not self.Track.IsPlaying and os.clock()-self.TrackAt>1.2 or self.Until and os.clock()>self.Until then self:Next() end
		return
	end
	if not now or not self.Name then
		local grip=rig.Grip
		-- Nobody needs the sword any more: it goes on the back, and after a while it is gone.
		if grip and not self.KeepSword then
			if grip.InHand and os.clock()-self.Quiet>14 then self:Begin({Name="sheathe"},.2)
			elseif not grip.InHand and os.clock()-self.Quiet>45 then grip.Model:Destroy() rig.Grip=nil end
		end
		local gun=rig.Gun
		if gun and not self.KeepGun then
			if gun.InHand and os.clock()-self.Quiet>20 then self:Begin({Name="holster"},.2)
			elseif not gun.InHand and os.clock()-self.Quiet>60 then gun.Model:Destroy() rig.Gun=nil end
		end
		-- Standing around for a while: something small, so that it looks alive.
		if not moving and not self.Name and self:Ask("Idle",false) and os.clock()-math.max(self.Quiet,self.Moved or 0)>(self.Wait or 18) then
			self.Wait=18+math.random()*22
			self:Begin({Name=self:HasGun() and "inspect" or self:HasSword() and "flourish" or ({"look around","stretch","look around","hands on hips","cross arms","nod"})[math.random(1,6)],Seconds=6},.3)
		end
		if moving then self.Moved=os.clock() end
		return
	end
	local move,time,before=now.Move,now.At,now.Last
	local grip=rig.Grip
	for _,entry in ipairs(move.sounds or {}) do if before<entry[1] and time>=entry[1] then sound(self,entry[2]) end end
	for _,entry in ipairs(move.effects or {}) do if before<entry[1] and time>=entry[1] then effects[entry[2]](self,entry[3],entry[4]) end end
	for _,entry in ipairs(move.grip or {}) do if grip and before<entry[1] and time>=entry[1] then grip:Put(entry[2]) end end
	if grip and move.swing then grip.Trail.Enabled=grip.InHand and time>=move.swing[1] and time<=move.swing[2] end
	for _,when in ipairs(move.fire or {}) do if before<when and time>=when then shoot(self) end end
	for _,entry in ipairs(move.parts or {}) do if before<entry[1] and time>=entry[1] then handle(self,entry[2]) end end
	for _,entry in ipairs(move.hold or {}) do if rig.Gun and before<entry[1] and time>=entry[1] then rig.Gun:Put(entry[2]) end end
	for _,entry in ipairs(move.stop or {}) do if before<entry[1] and time>=entry[1] then rig.Halt=entry[2] end end
	for kind,entry in pairs(long) do
		if move[kind] and time>=(move.from or 0) and os.clock()-(self.Z or 0)>entry[1] then self.Z=os.clock() entry[2](self) end
	end
	local step=move.step
	if step and time>step[1] and time<=step[2] then
		local way=step[4]=="side" and rig.Root.CFrame.RightVector or rig.Root.CFrame.LookVector
		local far=step[3]*(math.min(time,step[2])-math.max(before,step[1]))/(step[2]-step[1])
		local params=RaycastParams.new()
		params.FilterType=Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances=self:Ignored()
		local hit=workspace:Raycast(rig.Root.Position,way*(math.sign(far)*2+far),params)
		if not (hit and hit.Instance.CanCollide) then rig.Root.CFrame+=way*far end
	end
	if now.Done or self.Until and os.clock()>self.Until or self.Hurry and move.loop then self.Hurry=nil self:Next() end
end

-- ---------- asking for a move
function kit.Title(name) return name=="take the l" and "Take the L" or name=="t-pose" and "T-pose" or (name:gsub("^%l",string.upper)) end
local also={["shoot the gun"]="shoot",["shoot your gun"]="shoot",["shoot a gun"]="shoot",["fire"]="shoot",["fire the gun"]="shoot",["fire your gun"]="shoot",["shot"]="shoot",["bang"]="shoot",["single shot"]="shoot",["spray"]="full auto",["spray and pray"]="full auto",["auto"]="full auto",["fullauto"]="full auto",["full-auto"]="full auto",["mag dump"]="full auto",["dump the mag"]="full auto",["empty the mag"]="full auto",["burst fire"]="burst",["fire a burst"]="burst",["doubletap"]="double tap",["hipfire"]="hip fire",["shoot from the hip"]="hip fire",["crouch and shoot"]="crouch shot",["crouch shoot"]="crouch shot",["kneel and shoot"]="crouch shot",["jump and shoot"]="jump shot",["jumpshot"]="jump shot",["roll and shoot"]="roll shot",["combat roll"]="roll shot",["dive roll"]="roll shot",["reload the gun"]="reload",["reload your gun"]="reload",["inspect the gun"]="inspect",["inspect your gun"]="inspect",["gun inspect"]="inspect",["aim the gun"]="aim",["aim your gun"]="aim",["take aim"]="aim",["gun combo attack"]="gun combo",["john wick"]="gun combo",
	["runningman"]="running man",["the twist"]="twist",["chicken"]="chicken dance",["the worm"]="worm",["hype dance"]="hype",["gangnam style"]="gangnam",["double flip"]="double backflip",["double back flip"]="double backflip",["sideflip"]="side flip",["aerial"]="side flip",["spin kick"]="tornado kick",["spinning kick"]="tornado kick",["hero landing"]="superhero landing",["land like a superhero"]="superhero landing",["superhero"]="superhero landing",["power up"]="aura",["charge up"]="aura",["go super saiyan"]="aura",["aura farm"]="aura",["propose"]="kneel",["kneel down"]="kneel",["heart hands"]="heart",["make a heart"]="heart",["i love you"]="heart",["kiss"]="blow kiss",["blow me a kiss"]="blow kiss",["blow a kiss"]="blow kiss",["beckon"]="come here",["fight"]="fight combo",["martial arts"]="fight combo",["kung fu"]="fight combo",["sneak around"]="sneak",["tiptoe"]="sneak",["scratch your head"]="confused",["fold your arms"]="cross arms",["cross your arms"]="cross arms",["hand on hips"]="hands on hips",["call someone"]="phone",["call"]="phone",["sob"]="cry",["be sad"]="cry",["tremble"]="scared",["be scared"]="scared",["be angry"]="angry",["rage"]="angry",["tantrum"]="angry",["stomp"]="angry",["pass out"]="faint",["fall over"]="faint",["play dead"]="faint",["die"]="faint",
	["crossslash"]="cross slash",["x slash"]="cross slash",["heavy attack"]="heavy slash",["heavy"]="heavy slash",["whirl wind"]="whirlwind",["tornado slash"]="whirlwind",["quick draw"]="iaido",["samurai slash"]="iaido",["triple stab"]="triple thrust",["air slash"]="sword wave",["wave slash"]="sword wave",["sword beam"]="sword wave",["energy slash"]="sword wave",["slash wave"]="sword wave",["flip"]="backflip",["back flip"]="backflip",["front flip"]="frontflip",["dance 1"]="dance",["dance one"]="dance",["dance two"]="dance 2",["dance three"]="dance 3",["dance2"]="dance 2",["dance3"]="dance 3",["the griddy"]="griddy",["l"]="take the l",["the l"]="take the l",["l dance"]="take the l",["take the l dance"]="take the l",["the robot"]="robot",["robot dance"]="robot",["break dance"]="breakdance",["breakdancing"]="breakdance",["windmill"]="breakdance",["guitar"]="air guitar",["push up"]="pushups",["push-up"]="pushups",["pushup"]="pushups",["jumping jack"]="jumping jacks",["star jump"]="jumping jacks",["moon walk"]="moonwalk",["the moonwalk"]="moonwalk",
	["sword slash"]="slash",["slash your sword"]="slash",["swing your sword"]="slash",["swing the sword"]="slash",["swing"]="slash",["sword swing"]="slash",["stab"]="thrust",["lunge"]="thrust",["spin attack"]="spin slash",["sword spin"]="spin slash",["ground slam"]="slam",["slam attack"]="slam",["jump attack"]="slam",["dash attack"]="dash",["dash slash"]="dash",["combo attack"]="combo",["sword combo"]="combo",["big combo"]="super combo",["ultimate"]="super combo",["back slash"]="backslash",["upper cut"]="uppercut",["parry"]="block",["sword trick"]="flourish",["sword flourish"]="flourish",["twirl your sword"]="flourish",
	["sit down"]="sit",["lie down"]="sleep",["go to sleep"]="sleep",["nap"]="sleep",["take a nap"]="sleep",["say hi"]="wave",["wave at me"]="wave",["wave to me"]="wave",["hello"]="wave",["tpose"]="t-pose",["t pose"]="t-pose",["muscles"]="flex",["show your muscles"]="flex",["yes"]="nod",["shake your head"]="no",["head shake"]="no",["celebrate"]="victory",["win dance"]="victory",["bow down"]="bow",["punch combo"]="punch",["box"]="punch",["roundhouse"]="kick",["roundhouse kick"]="kick",["face palm"]="facepalm",["head bang"]="headbang",["applaud"]="clap",["cart wheel"]="cartwheel",["hand stand"]="handstand",["yoga"]="meditate",["levitate"]="meditate",["float"]="meditate",["laugh at me"]="laugh",["bow to me"]="bow",["salute me"]="salute",["dance for me"]="dance",["start dancing"]="dance"}
-- The real name of a move for what somebody wrote, or nil: "back flips" is "backflip".
function kit.Find(name)
	name=tostring(name or ""):lower():gsub("^%s+",""):gsub("%s+$","")
	for _=1,3 do
		if also[name] then return also[name] end
		if (moves[name] or tracks[name] or kit.Chains[name]) and name~="hold" and name~="gun hold" and name~="talk" then return name end
		local short=name:gsub("s$","") if short==name then short=name:gsub("ing$","") end
		if short==name then break end
		name=short
	end
	return nil
end
-- Does it loop until it is stopped?
function kit.Loops(name) return tracks[name] and tracks[name].loop==true or moves[name]~=nil and moves[name].loop==true end
-- Plays a move, a chain like "combo", or the number of a Roblox animation. more: Times, Seconds (for loops), After (when the current one is over), At (what the gun shoots at).
-- Gives back the list of steps, or nil and what is wrong.
function Actor:Play(name,more)
	more=more or {}
	name=tostring(name or ""):lower()
	if not (moves[name] or tracks[name] or kit.Chains[name]) then name=kit.Find(name) or name end
	local list={}
	local times=clamp(math.floor(tonumber(more.Times) or 1),1,10)
	if not more.After then self.At=more.At end
	for _=1,times do
		if kit.Chains[name] then for _,part in ipairs(kit.Chains[name]) do list[#list+1]={Name=part} end
		elseif tracks[name] then
			local set=tracks[name][self.Rig.Kind]
			list[#list+1]={Name=name,Track=set[math.random(1,#set)],Loop=tracks[name].loop,Seconds=more.Seconds}
		elseif moves[name] and name~="hold" and name~="gun hold" then list[#list+1]={Name=name,Seconds=more.Seconds}
		elseif name:match("^%d%d%d%d+$") then list[#list+1]={Name="animation "..name,Track=tonumber(name),Loop=true,Seconds=more.Seconds or 12}
		else return nil,"There is no move called \""..name.."\". There are: "..table.concat(kit.Emotes,", ")..". With the sword: "..table.concat(kit.Blades,", ")..". With the gun: "..table.concat(kit.Shots,", ").."." end
		-- A loop that comes several times is one that takes longer.
		if list[#list].Loop or moves[name] and moves[name].loop then break end
	end
	if more.After and self.Name and not self.Mood then
		for _,step in ipairs(list) do self.Queue[#self.Queue+1]=step end
		if self.Until then self.Until=math.min(self.Until,os.clock()+5) end
	else
		table.clear(self.Queue)
		for index=2,#list do self.Queue[index-1]=list[index] end
		self:Begin(list[1])
	end
	return list
end
function Actor:Stop()
	table.clear(self.Queue)
	if self.Name then self:Rest(.25) end
end
return kit
