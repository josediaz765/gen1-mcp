-- Gen1 companion moves: 42 emotes and 12 sword moves for R6 and R15 characters, with a sword, sounds and effects.
--
--   local Moves = loadstring(game:HttpGet("https://raw.githubusercontent.com/josediaz765/gen1-mcp/main/companion/CompanionMoves.luau"))()
--   local actor = Moves.new(game.Players.LocalPlayer.Character)
--   actor:Play("backflip")
--   actor:Play("super combo")
--   actor:Stop()
--
-- What it moves is only seen on this screen. The README next to this file lists every move and option.
local run,players,tweens=game:GetService("RunService"),game:GetService("Players"),game:GetService("TweenService")
local rad,clamp=math.rad,math.clamp
local V,C=Vector3.new,CFrame.new
local none=CFrame.identity
-- Format changes when a hub has to be changed as well to use this file.
local kit={Version="1.0.0",Format=1,Source="https://raw.githubusercontent.com/josediaz765/gen1-mcp/main/companion/",Folder="XLQPGen1Modules",Moves={}}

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
add("overhead",{len=.78,full=true,sword=true,swing={.24,.44},sounds={{.24,"slash"}},effects={{.38,"sparks",5}},step={.2,.36,2},keys={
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
add("spin slash",{len=.86,full=true,sword=true,swing={.16,.6},sounds={{.16,"slash"},{.38,"slash"}},keys={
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
add("slam",{len=1.28,full=true,sword=true,swing={.5,.76},sounds={{.24,"lunge"},{.6,"slash"},{.72,"boom"}},effects={{.72,"ring",4.6},{.72,"sparks",5}},step={.3,.7,3},keys={
	at(0,"s",guard),
	at(.22,"o",with(guard,{rs={-20,0,16},re={30,0,0},sword={-70,0,0},ls={-24,0,-16},waist={-24,0,0},root={-6,0,0,0,0,0},squat={.95},rh={0,0,6},lh={0,0,-6}})),
	at(.5,"o",with(guard,{rs={176,0,6},re={66,0,0},ls={170,-14,-4},le={74,0,0},sword={0,0,0},waist={20,0,0},root={12,0,0,0,4.6,0},rh={-22,0,4},rk={-70,0,0},lh={26,0,-4},lk={-80,0,0},neck={-6,0,0},squat={0}})),
	at(.72,"i",with(guard,{rs={93,18,0},re={6,0,0},ls={95,-34,0},le={12,0,0},sword={-65,0,0},waist={-44,0,0},root={-12,0,0,0,-.1,-.3},rh={-30,0,7},lh={48,0,-6},neck={26,0,0},squat={.95}})),
	at(1.0,"s",with(guard,{rs={92,18,0},re={6,0,0},ls={94,-34,0},le={12,0,0},sword={-65,0,0},waist={-46,0,0},root={-12,0,0,0,-.1,-.3},rh={-30,0,7},lh={48,0,-6},neck={28,0,0},squat={.98}})),
	at(1.28,"s",guard)}})
add("block",{len=1.5,full=true,sword=true,sounds={{.42,"clash"}},effects={{.42,"sparks",2.4,1.2}},keys={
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
add("sheathe",{len=.8,sword=true,grip={{.5,"back"}},sounds={{.46,"unsheath"}},keys={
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

-- Emotes Roblox made itself. They are animations of the site, one for each kind of body.
local tracks={
	wave={R6={128777973},R15={507770239}},point={R6={128853357},R15={507770453}},cheer={R6={129423030},R15={507770677}},laugh={R6={129423131},R15={507770818}},
	dance={R6={182435998,182491037,182491065},R15={507771019,507771955,507772104},loop=true},["dance 2"]={R6={182436842,182491248,182491277},R15={507776043,507776720,507776879},loop=true},["dance 3"]={R6={182436935,182491368,182491423},R15={507777268,507777451,507777623},loop=true},
}
kit.Tracks=tracks
kit.Chains={combo={"slash","backslash","thrust","spin slash","overhead"},["super combo"]={"dash","backslash","uppercut","spin slash","slam","flourish"}}

-- What the lists show, in this order: name, icon, words for the button.
kit.Emotes={"wave","dance","dance 2","dance 3","griddy","floss","take the l","moonwalk","robot","breakdance","air guitar","headbang","dab","backflip","frontflip","cartwheel","handstand","spin","cheer","laugh","clap","victory","flex","bow","salute","point","kick","punch","pushups","jumping jacks","zombie","facepalm","shrug","think","nod","no","stretch","look around","sit","sleep","meditate","t-pose"}
kit.Blades={"combo","super combo","slash","backslash","overhead","uppercut","thrust","spin slash","dash","slam","block","flourish"}

-- ---------- reading a move
local function compile(move)
	if move.Channels then return move.Channels end
	local channels={}
	for _,frame in ipairs(move.keys) do
		for key,value in pairs(frame) do
			if type(key)=="string" then
				local list=channels[key]
				if not list then list={Out={0,0,0,0,0,0}} channels[key]=list end
				list[#list+1]={frame[1],eases[frame[2]] or eases.s,value}
			end
		end
	end
	-- A joint that is only named in some frames is straight in the others.
	for key,list in pairs(channels) do
		if #list<#move.keys then
			local named={}
			for _,entry in ipairs(list) do named[entry[1]]=true end
			for _,frame in ipairs(move.keys) do if not named[frame[1]] then list[#list+1]={frame[1],eases[frame[2]] or eases.s,{0,0,0,0,0,0}} end end
			table.sort(list,function(a,b) return a[1]<b[1] end)
		end
	end
	move.Channels=channels
	return channels
end
local function sample(move,time)
	local channels=compile(move)
	for _,list in pairs(channels) do
		local out=list.Out
		local after=#list
		for index,entry in ipairs(list) do if entry[1]>time then after=index break end end
		local b=list[after]
		local a=list[math.max(1,b[1]>time and after-1 or after)]
		local part=b[1]>a[1] and b[2](clamp((time-a[1])/(b[1]-a[1]),0,1)) or 1
		for index=1,6 do local x,y=a[3][index] or 0,b[3][index] or 0 out[index]=x+(y-x)*part end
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
		self.Leg=(math.abs(self.Joints.rk.C0.Y-self.Joints.rh.C1.Y)+math.abs(self.Joints.ra.C0.Y-self.Joints.rk.C1.Y))/2
	end
	return self
end
-- Two bones to a place: how the shoulder turns and how far the elbow closes.
local function reachFor(reach,place,right,six)
	local target=V(place[1]*math.abs(reach.From.X),reach.From.Y+(place[2]-.55)*reach.Scale,place[3]*reach.Scale)-reach.From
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
function Rig:Solve(move,time,out)
	local pose=sample(move,time)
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
	local waist=pose.waist and turn(pose.waist.Out)
	local root=pose.root and pose.root.Out or (pose.squat or six and waist) and blank
	if root then
		local down=root[5]
		if six and down<0 and not move.low then down*=.25 end
		down-=six and drop*.22 or drop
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
		if hand then
			local spin,closed,shift=reachFor(self[side.."Reach"],hand.Out,side=="r",six)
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
function Rig:Switch(move,fade)
	self.Now=move and {Move=move,At=0,Last=-1} or nil
	self.Fade,self.FadeTime=0,math.max(.02,fade or .15)
	for _,joint in pairs(self.Joints) do joint.From=joint.Last end
	if self.Grip then self.Grip.From=self.Grip.Last end
end
-- One frame. The Animator wrote its pose just before, so what is there now is where the body would be without us.
function Rig:Step(dt)
	for _,joint in pairs(self.Joints) do
		local now=joint.Object.Transform
		if not (joint.Wrote and now:FuzzyEq(joint.Wrote,1e-4)) then joint.Base=now end
	end
	self.Fade=math.min(1,self.Fade+dt/self.FadeTime)
	local soft=eases.s(self.Fade)
	local now=self.Now
	local out={}
	local pose
	if now then
		now.Last=now.At
		now.At+=dt*(now.Speed or 1)
		local move=now.Move
		if now.At>=move.len then
			if move.loop then local from=move.from or 0 now.At=from+(now.At-from)%(move.len-from) now.Last=now.At-dt now.Rounds=(now.Rounds or 0)+1 else now.At=move.len now.Done=true end
		end
		pose=self:Solve(move,now.At,out)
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
	return now
end

-- ---------- the sword
local colors={blue=Color3.fromRGB(64,150,255),red=Color3.fromRGB(255,48,48),green=Color3.fromRGB(56,255,120),purple=Color3.fromRGB(160,76,255),pink=Color3.fromRGB(255,96,200),gold=Color3.fromRGB(255,186,48),yellow=Color3.fromRGB(255,226,64),white=Color3.fromRGB(232,240,255),orange=Color3.fromRGB(255,122,36),cyan=Color3.fromRGB(60,236,255),black=Color3.fromRGB(48,34,74)}
kit.Colors=colors
local function tint(value) return typeof(value)=="Color3" and value or colors[tostring(value or "blue"):lower()] or colors.blue end
-- Four meshes, one for each material: where their middle is, how big they are, and how they look.
local forged={
	steel={At=V(0,0,-2.58),Size=V(0.152,0.83,3.96),Material=Enum.Material.Metal,Color=Color3.fromRGB(206,216,232),Reflectance=.16},
	gold={At=V(0,0,-0.101),Size=V(0.344,1.6713,2.002),Material=Enum.Material.Metal,Color=Color3.fromRGB(232,174,74),Reflectance=.12},
	dark={At=V(0,0,-1.7525),Size=V(0.284,0.256,4.335),Material=Enum.Material.SmoothPlastic,Color=Color3.fromRGB(26,26,40),Reflectance=.04},
	glow={At=V(0,0,-1.9405),Size=V(0.404,0.6289,5.319),Material=Enum.Material.Neon},
}
local pieces
-- The meshes are files on GitHub. They are fetched once and stay in the folder. Where files are not possible they are built in memory.
local function meshFrom(name)
	local assets=game:GetService("AssetService")
	local options={CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise}
	local file="sword-1/"..name..".mesh"
	local path=kit.Folder.."/CompanionSword-1-"..name..".mesh"
	local data=isfile and isfile(path) and readfile(path) or nil
	if not data or data:sub(1,12)~="version 2.00" then
		data=game:HttpGet(kit.Source..file)
		assert(data:sub(1,12)=="version 2.00","the sword could not be downloaded")
		if writefile then
			if makefolder and isfolder and not isfolder(kit.Folder) then makefolder(kit.Folder) end
			writefile(path,data)
		end
	end
	if getcustomasset then
		local ok,part=pcall(function() return assets:CreateMeshPartAsync(Content.fromUri(getcustomasset(path)),options) end)
		if ok and part then return part end
	end
	local mesh=assets:CreateEditableMesh()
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
	return assets:CreateMeshPartAsync(Content.fromObject(mesh),options)
end
-- Fetches the sword in the background. Until it is here a simple one takes its place.
function kit.Prepare()
	if pieces or kit.Fetching then return end
	kit.Fetching=true
	task.spawn(function()
		local made={}
		local ok,problem=pcall(function() for name in pairs(forged) do made[name]=meshFrom(name) end end)
		kit.Fetching=nil
		if ok then pieces=made else kit.SwordProblem=tostring(problem) end
	end)
end
function kit.SwordReady() return pieces~=nil end
local function forge(rig,color)
	color=tint(color)
	local s=clamp(rig.Scale,.6,1.6)
	local model=Instance.new("Model")
	model.Name="Sword"
	local handle=Instance.new("Part")
	handle.Name,handle.Size,handle.Transparency="Handle",V(.2,.2,1)*s,1
	local function settle(piece)
		piece.CanCollide,piece.CanQuery,piece.CanTouch,piece.Massless,piece.Anchored=false,false,false,true,false
		piece.Parent=model
		if piece~=handle then local weld=Instance.new("WeldConstraint") weld.Part0,weld.Part1,weld.Parent=handle,piece,piece end
		return piece
	end
	settle(handle)
	local glow
	if pieces then
		for name,look in pairs(forged) do
			local piece=pieces[name]:Clone()
			piece.Name,piece.Size,piece.CFrame,piece.Material=name,look.Size*s,C(look.At*s),look.Material
			piece.Color,piece.Reflectance,piece.CastShadow=look.Color or color,look.Reflectance or 0,name~="glow"
			settle(piece)
			if name=="glow" then glow=piece end
		end
	else
		local function block(name,size,place,look) local piece=Instance.new("Part") piece.Name,piece.Size,piece.CFrame,piece.Material,piece.Color=name,size*s,C(place*s),look.Material,look.Color or color return settle(piece) end
		block("dark",V(.2,.22,1),V(),forged.dark)
		block("gold",V(.24,1.3,.2),V(0,0,-.6),forged.gold)
		block("steel",V(.13,.46,3.8),V(0,0,-2.6),forged.steel)
		glow=block("glow",V(.16,.08,3.4),V(0,0,-2.5),forged.glow)
	end
	local low,high=Instance.new("Attachment"),Instance.new("Attachment")
	low.Position,high.Position=V(0,0,-1.2)*s,V(0,0,-4.5)*s
	low.Parent,high.Parent=handle,handle
	local trail=Instance.new("Trail")
	trail.Attachment0,trail.Attachment1=high,low
	trail.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.38),NumberSequenceKeypoint.new(.5,.72),NumberSequenceKeypoint.new(1,1)})
	trail.WidthScale=NumberSequence.new(1,.35)
	trail.Lifetime,trail.LightEmission,trail.MinLength,trail.FaceCamera,trail.Enabled=.2,.85,.02,false,false
	trail.Parent=handle
	local light=Instance.new("PointLight")
	light.Range,light.Brightness=7,.7
	light.Parent=glow
	model.PrimaryPart=handle
	local hand=rig.Hand
	local palm=hand:FindFirstChild("RightGripAttachment")
	local joint=Instance.new("Motor6D")
	joint.Name="SwordGrip"
	local grip={Model=model,Joint=joint,Trail=trail,Handle=handle,Plain=pieces==nil,
		Palm=rig.Kind=="R15" and C(palm and palm.Position or V(0,-.15*s,0)) or C(0,-hand.Size.Y*.5+.12,0),Last=CFrame.Angles(rad(-34),0,0)}
	function grip:Paint(value)
		value=tint(value)
		glow.Color,light.Color=value,value
		trail.Color=ColorSequence.new(value:Lerp(Color3.new(1,1,1),.45),value)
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

-- ---------- sounds and effects
local waves={slash="rbxasset://sounds/swordslash.wav",lunge="rbxasset://sounds/swordlunge.wav",unsheath="rbxasset://sounds/unsheath.wav",boom="rbxasset://sounds/collide.wav",clash="rbxasset://sounds/metal.mp3",jump="rbxasset://sounds/action_jump.mp3"}
local function sound(me,name)
	local volume=me:Ask("Volume",.45)
	if not volume or volume<=0 then return end
	local node=me.Sounds[name]
	if not node then
		node=Instance.new("Sound")
		node.Name,node.SoundId,node.RollOffMaxDistance,node.RollOffMinDistance="Gen1"..name,waves[name],70,8
		node.Parent=me.Rig.Root
		me.Sounds[name]=node
	end
	node.Volume=volume*(name=="boom" and 1.3 or name=="jump" and .5 or .8)
	node.PlaybackSpeed=name=="boom" and .6 or .94+math.random()*.14
	node.TimePosition=0
	node:Play()
end
local function scrap(node,after) task.delay(after,function() node:Destroy() end) end
local function loose(size,place,color,material)
	local part=Instance.new("Part")
	part.Anchored,part.CanCollide,part.CanQuery,part.CanTouch,part.CastShadow=true,false,false,false,false
	part.Size,part.CFrame,part.Color,part.Material=size,place,color,material or Enum.Material.Neon
	part:SetAttribute("XLQPCompanion",true)
	part.Parent=workspace
	return part
end
local function ground(me,place)
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances=me:Ignored()
	local hit=workspace:Raycast(place+V(0,2,0),V(0,-12,0),params)
	return hit and hit.Position or place-V(0,3,0)
end
local effects={}
function effects.ring(me,far)
	local rig,color=me.Rig,tint(me:Ask("Color","blue"))
	local middle=ground(me,(rig.Root.CFrame*C(0,0,-(far or 3))).Position)
	for index=1,2 do
		task.delay((index-1)*.08,function()
			local ring=loose(V(.12,2,2),C(middle+V(0,.08*index,0))*CFrame.Angles(0,0,math.pi/2),color)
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
	local spot=loose(V(.1,.1,.1),C(place),color)
	spot.Transparency=1
	local burst=Instance.new("ParticleEmitter")
	burst.Texture="rbxasset://textures/particles/sparkles_main.dds"
	burst.Color=ColorSequence.new(Color3.new(1,1,1),color)
	burst.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,0)})
	burst.Lifetime,burst.Speed,burst.SpreadAngle=NumberRange.new(.25,.6),NumberRange.new(9,20),Vector2.new(75,75)
	burst.Acceleration,burst.LightEmission,burst.Rate,burst.Drag=V(0,-34,0),1,0,2
	burst.Parent=spot
	burst:Emit(26)
	scrap(spot,.9)
end
local function zzz(rig)
	local head=rig.Model:FindFirstChild("Head")
	if not head then return end
	local board=Instance.new("BillboardGui")
	board.Name,board.Size,board.StudsOffsetWorldSpace,board.LightInfluence="Gen1Z",UDim2.fromScale(1.1,1.1),V(0,1.1,0),0
	local text=Instance.new("TextLabel")
	text.BackgroundTransparency,text.Size,text.Text,text.TextScaled,text.Font=1,UDim2.fromScale(1,1),"z",true,Enum.Font.GothamBold
	text.TextColor3,text.TextStrokeTransparency=Color3.new(1,1,1),.6
	text.Parent=board
	board.Parent=head
	tweens:Create(board,TweenInfo.new(1.7,Enum.EasingStyle.Sine,Enum.EasingDirection.Out),{StudsOffsetWorldSpace=V(.7,3.2,0),Size=UDim2.fromScale(1.7,1.7)}):Play()
	tweens:Create(text,TweenInfo.new(1.7,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{TextTransparency=1,TextStrokeTransparency=1}):Play()
	scrap(board,1.75)
end

-- ---------- somebody who moves
local Actor={}
Actor.__index=Actor
-- options, all of them optional: Volume (0 to 1), Color of the sword (a name or a Color3), Idle (small moves while standing),
-- Look (a part the head turns to), Ignore (instances the floor and wall checks skip), Manual (you call actor:Step(dt) yourself). Each may be a function.
function kit.new(model,options)
	local rig=kit.Body(model)
	if not rig then return nil,"This is not an R6 or R15 character." end
	kit.Prepare()
	local me=setmetatable({Rig=rig,Model=model,Humanoid=rig.Humanoid,Root=rig.Root,Options=options or {},Sounds={},Queue={},Loaded={},Quiet=os.clock()},Actor)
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
	local list={self.Model}
	for _,item in ipairs(self:Ask("Ignore",{})) do list[#list+1]=item end
	return list
end
function Actor:Destroy()
	if self.Link then self.Link:Disconnect() self.Link=nil end
	for _,track in pairs(self.Loaded) do pcall(function() track:Stop(0) track:Destroy() end) end
	for _,node in pairs(self.Sounds) do node:Destroy() end
	if self.Rig.Grip then self.Rig.Grip.Model:Destroy() self.Rig.Grip=nil end
	pcall(function() for _,joint in pairs(self.Rig.Joints) do if joint.Wrote then joint.Object.Transform=joint.Base end end end)
end
function Actor:Hush() if self.Track then self.Track:Stop(.2) self.Track=nil end end
-- Back to walking and standing, or to holding the sword.
function Actor:Rest(fade)
	self.Name,self.Until=nil,nil
	self:Hush()
	local grip=self.Rig.Grip
	if grip then grip.Trail.Enabled=false end
	self.Rig:Switch(grip and grip.InHand and moves.hold or nil,fade or .22)
end
function Actor:Next()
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
	if move.sword and name~="draw" and not rig.Grip.InHand then
		table.insert(self.Queue,1,step)
		return self:Begin({Name="draw"},.1)
	end
	if not move.sword and rig.Grip and rig.Grip.InHand and (move.low or move.full and move.loop or move.keys[1].rhand) then
		table.insert(self.Queue,1,step)
		return self:Begin({Name="sheathe"},.12)
	end
	rig:Switch(move,fade or .14)
	if move.loop then self.Until=os.clock()+(step.Seconds or (move.low and 600 or 20)) end
end
function Actor:Busy() return self.Name~=nil and (self.Track~=nil or moves[self.Name]~=nil and moves[self.Name].full==true) end
function Actor:HasSword() local grip=self.Rig.Grip return grip~=nil and grip.InHand==true end
function Actor:Paint(color) if self.Rig.Grip then self.Rig.Grip:Paint(color) end end
-- One frame.
function Actor:Step(dt)
	local rig=self.Rig
	if not rig.Root.Parent then return end
	dt=math.min(dt,.1)
	-- The real sword is here: it takes the place of the simple one.
	if rig.Grip and rig.Grip.Plain and pieces then
		local where=rig.Grip.InHand and "hand" or "back"
		rig.Grip.Model:Destroy()
		rig.Grip=forge(rig,self:Ask("Color","blue"))
		rig.Grip:Put(where)
	end
	-- MoveTo leaves MoveDirection at zero, so the speed tells.
	local pace=rig.Root.AssemblyLinearVelocity
	local moving=pace.X*pace.X+pace.Z*pace.Z>.8
	self.Moving=moving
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
		-- Standing around for a while: something small, so that it looks alive.
		if not moving and not self.Name and self:Ask("Idle",false) and os.clock()-math.max(self.Quiet,self.Moved or 0)>(self.Wait or 18) then
			self.Wait=18+math.random()*22
			self:Begin({Name=({"look around","stretch","look around","nod"})[math.random(1,4)]},.3)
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
	if move.zzz and time>(move.from or 0) and os.clock()-(self.Z or 0)>1.1 then self.Z=os.clock() zzz(rig) end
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
local also={["flip"]="backflip",["back flip"]="backflip",["front flip"]="frontflip",["dance 1"]="dance",["dance one"]="dance",["dance two"]="dance 2",["dance three"]="dance 3",["dance2"]="dance 2",["dance3"]="dance 3",["the griddy"]="griddy",["l"]="take the l",["the l"]="take the l",["l dance"]="take the l",["take the l dance"]="take the l",["the robot"]="robot",["robot dance"]="robot",["break dance"]="breakdance",["breakdancing"]="breakdance",["windmill"]="breakdance",["guitar"]="air guitar",["push up"]="pushups",["push-up"]="pushups",["pushup"]="pushups",["jumping jack"]="jumping jacks",["star jump"]="jumping jacks",["moon walk"]="moonwalk",["the moonwalk"]="moonwalk",
	["sword slash"]="slash",["slash your sword"]="slash",["swing your sword"]="slash",["swing the sword"]="slash",["swing"]="slash",["sword swing"]="slash",["stab"]="thrust",["lunge"]="thrust",["spin attack"]="spin slash",["sword spin"]="spin slash",["ground slam"]="slam",["slam attack"]="slam",["jump attack"]="slam",["dash attack"]="dash",["dash slash"]="dash",["combo attack"]="combo",["sword combo"]="combo",["big combo"]="super combo",["ultimate"]="super combo",["ultra combo"]="super combo",["back slash"]="backslash",["upper cut"]="uppercut",["parry"]="block",["sword trick"]="flourish",["sword flourish"]="flourish",["twirl your sword"]="flourish",
	["sit down"]="sit",["lie down"]="sleep",["go to sleep"]="sleep",["nap"]="sleep",["take a nap"]="sleep",["say hi"]="wave",["wave at me"]="wave",["wave to me"]="wave",["hello"]="wave",["tpose"]="t-pose",["t pose"]="t-pose",["muscles"]="flex",["show your muscles"]="flex",["yes"]="nod",["shake your head"]="no",["head shake"]="no",["celebrate"]="victory",["win dance"]="victory",["bow down"]="bow",["punch combo"]="punch",["box"]="punch",["roundhouse"]="kick",["roundhouse kick"]="kick",["face palm"]="facepalm",["head bang"]="headbang",["applaud"]="clap",["cart wheel"]="cartwheel",["hand stand"]="handstand",["yoga"]="meditate",["levitate"]="meditate",["float"]="meditate",["laugh at me"]="laugh",["bow to me"]="bow",["salute me"]="salute",["dance for me"]="dance",["start dancing"]="dance"}
-- The real name of a move for what somebody wrote, or nil: "back flips" is "backflip".
function kit.Find(name)
	name=tostring(name or ""):lower():gsub("^%s+",""):gsub("%s+$","")
	for _=1,3 do
		if also[name] then return also[name] end
		if (moves[name] or tracks[name] or kit.Chains[name]) and name~="hold" and name~="talk" then return name end
		local short=name:gsub("s$","") if short==name then short=name:gsub("ing$","") end
		if short==name then break end
		name=short
	end
	return nil
end
-- Does it loop until it is stopped?
function kit.Loops(name) return tracks[name] and tracks[name].loop==true or moves[name]~=nil and moves[name].loop==true end
-- Plays a move, a chain like "combo", or the number of a Roblox animation. more: Times, Seconds (for loops), After (when the current one is over).
-- Gives back the list of steps, or nil and what is wrong.
function Actor:Play(name,more)
	more=more or {}
	name=tostring(name or ""):lower()
	if not (moves[name] or tracks[name] or kit.Chains[name]) then name=kit.Find(name) or name end
	local list={}
	local times=clamp(math.floor(tonumber(more.Times) or 1),1,10)
	for _=1,times do
		if kit.Chains[name] then for _,part in ipairs(kit.Chains[name]) do list[#list+1]={Name=part} end
		elseif tracks[name] then
			local set=tracks[name][self.Rig.Kind]
			list[#list+1]={Name=name,Track=set[math.random(1,#set)],Loop=tracks[name].loop,Seconds=more.Seconds}
		elseif moves[name] and name~="hold" then list[#list+1]={Name=name,Seconds=more.Seconds}
		elseif name:match("^%d%d%d%d+$") then list[#list+1]={Name="animation "..name,Track=tonumber(name),Loop=true,Seconds=more.Seconds or 12}
		else return nil,"There is no move called \""..name.."\". There are: "..table.concat(kit.Emotes,", ")..". With the sword: "..table.concat(kit.Blades,", ").."." end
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
