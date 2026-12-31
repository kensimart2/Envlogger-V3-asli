local function getEnvironment()
    if getfenv then
        local ok, result = pcall(getfenv, 1)
        if ok and type(result) == "table" then
            return result
        end
    end
    return _ENV or _G
end

local environment = getEnvironment()
local stringLib = environment.string or string
local mathLib = environment.math or math
local tableLib = environment.table or table
local bit32Lib = environment.bit32 or bit32
local bufferLib = environment.buffer or buffer
local osLib = environment.os or os
local debugLibrary = environment.debug or debug

local typeFn = environment.type or type
local typeofFn = environment.typeof or typeof
local pcallFn = environment.pcall or pcall
local xpcallFn = environment.xpcall or xpcall
local assertFn = environment.assert or assert
local rawgetFn = environment.rawget or rawget
local rawequalFn = environment.rawequal or rawequal
local getmetatableFn = environment.getmetatable or getmetatable
local pairsFn = environment.pairs or pairs
local nextFn = environment.next or next
local selectFn = environment.select or select
local tonumberFn = environment.tonumber or tonumber
local debugInfo = debugLibrary and debugLibrary.info
local stringDump = stringLib and stringLib.dump
local tableIsFrozen = tableLib and tableLib.isfrozen
local osClock = osLib and osLib.clock
local bufferCreate = bufferLib and bufferLib.create
local bufferWriteU8 = bufferLib and bufferLib.writeu8
local bufferReadF64 = bufferLib and bufferLib.readf64
local bufferWriteF64 = bufferLib and bufferLib.writef64
local bufferReadU32 = bufferLib and bufferLib.readu32

local UINT32 = 4294967296

local function bitXor(a, b)
    a = a % UINT32
    b = b % UINT32
    local result = 0
    local place = 1
    while a > 0 or b > 0 do
        if a % 2 ~= b % 2 then
            result = result + place
        end
        a = mathLib.floor(a / 2)
        b = mathLib.floor(b / 2)
        place = place * 2
    end
    return result
end

local function bitAnd(a, b)
    a = a % UINT32
    b = b % UINT32
    local result = 0
    local place = 1
    while a > 0 and b > 0 do
        if a % 2 == 1 and b % 2 == 1 then
            result = result + place
        end
        a = mathLib.floor(a / 2)
        b = mathLib.floor(b / 2)
        place = place * 2
    end
    return result
end

local function bitOr(a, b)
    a = a % UINT32
    b = b % UINT32
    local result = 0
    local place = 1
    while a > 0 or b > 0 do
        if a % 2 == 1 or b % 2 == 1 then
            result = result + place
        end
        a = mathLib.floor(a / 2)
        b = mathLib.floor(b / 2)
        place = place * 2
    end
    return result
end

local function bitLeftShift(value, shift)
    if shift >= 32 or shift <= -32 then
        return 0
    end
    value = value % UINT32
    if shift < 0 then
        return mathLib.floor(value / (2 ^ (-shift)))
    end
    return (value * (2 ^ shift)) % UINT32
end

local function bitRightShift(value, shift)
    if shift >= 32 or shift <= -32 then
        return 0
    end
    value = value % UINT32
    if shift < 0 then
        return (value * (2 ^ (-shift))) % UINT32
    end
    return mathLib.floor(value / (2 ^ shift))
end

local function mixScore(a, b)
    return (a * 20441 + b) % UINT32
end

-- @hookclosure peak
local function auditEnvironment(environment, initialScore)
    local score = initialScore
    local state = {}
    local candidate
    local key
    local value

    score=(score*20441+bitXor(bitXor(#typeFn(typeFn)*21129,mathLib.floor(1000/3)*611),stringLib.byte(typeFn(0),1)))%((2^16)*(2^16))
    if debugLibrary and debugLibrary['gethook']then
         state[7],state[8]=pcallFn(debugLibrary['gethook'])
        if state[7]and state[8]~=nil then
             score=mixScore(score,597438)
        end 
    end
    state[17]={stringLib.byte,stringLib.char,stringLib.sub,stringLib.reverse,tableLib.concat,rawgetFn,rawequalFn,typeFn}
    for index=1,#state[17]do
         candidate=state[17][index]
        if typeFn(candidate)~="function" then
             score=mixScore(score,42836)
        end 
        if environment['getgenv']==nil then

            if stringDump and pcallFn(stringDump,candidate)then
                 score=mixScore(score,42836)
            end 
            if debugInfo then
                 state[7],state[8]=debugInfo(candidate,'sl')
                if state[7]~='[C]'or state[8]~=-1 then
                     score=mixScore(score,836574)
                end 
            end 
        end 
    end
    state[18]={nextFn,pairsFn,selectFn,tonumberFn,tableLib.unpack,pcallFn,assertFn}
    for index=1,#state[18]do
         candidate=state[18][index]
        if typeFn(candidate)~="function" then
             score=mixScore(score,42836)
        end 
        if environment['getgenv']==nil then

            if stringDump and pcallFn(stringDump,candidate)then
                 score=mixScore(score,42836)
            end 
            if debugInfo then
                 state[7],state[8]=debugInfo(candidate,'sl')
                if state[7]~='[C]'or state[8]~=-1 then
                     score=mixScore(score,836574)
                end 
            end 
        end 
    end
    state[19]={bufferCreate,bufferWriteU8,bufferReadF64,bufferWriteF64,bit32Lib and bit32Lib['bxor'],bit32Lib and bit32Lib['band'],bit32Lib and bit32Lib['bor'],bit32Lib and bit32Lib['lshift'],bit32Lib and bit32Lib['rshift']}
    for index=1,9 do
         candidate=state[19][index]
        if candidate~=nil then

            if typeFn(candidate)~="function" then
                 score=mixScore(score,42836)
            end 
            if environment['getgenv']==nil then

                if stringDump and pcallFn(stringDump,candidate)then
                     score=mixScore(score,42836)
                end 
                if debugInfo then
                     state[7],state[8]=debugInfo(candidate,'sl')
                    if state[7]~='[C]'or state[8]~=-1 then
                         score=mixScore(score,836574)
                    end 
                end 
            end 
        end 
    end 
    if environment['getgenv']==nil and debugInfo then
         state[1]=debugInfo(stringLib.byte,'n')
        if state[1]~=nil and state[1]~=""and state[1]~='byte'then
             score=mixScore(score,937065)
        end
    state[1]=debugInfo(stringLib.sub,'n')
        if state[1]~=nil and state[1]~=""and state[1]~='sub'then
             score=mixScore(score,937065)
        end 
        if bufferReadF64 then
             state[1]=debugInfo(bufferReadF64,'n')
            if state[1]~=nil and state[1]~=""and state[1]~='tostring'then
                 score=mixScore(score,937065)
            end 
        end 
    end 
    if environment['getgenv']==nil and tableIsFrozen then

        if stringLib and not tableIsFrozen(stringLib)then
             score=mixScore(score,863766)
        end 
        if mathLib and not tableIsFrozen(mathLib)then
             score=mixScore(score,863766)
        end 
        if bit32Lib and not tableIsFrozen(bit32Lib)then
             score=mixScore(score,863766)
        end 
        if bufferLib and not tableIsFrozen(bufferLib)then
             score=mixScore(score,863766)
        end 
    end 
    if typeFn(environment)=="table" then

        if environment['getgenv']==nil then
             state[2]=getmetatableFn and getmetatableFn(environment)
            if typeFn(state[2])=="table" then
                 state[3]=rawgetFn(state[2],'__index')
                if(typeFn(state[3])=="function" and((stringDump and pcallFn(stringDump,state[3]))or(debugInfo and debugInfo(state[3],'s')~='[C]')))or(typeFn(rawgetFn(state[2],'__newindex'))=="function" and((stringDump and pcallFn(stringDump,rawgetFn(state[2],'__newindex')))or(debugInfo and debugInfo(rawgetFn(state[2],'__newindex'),'s')~='[C]')))or(typeFn(rawgetFn(state[2],'__call'))=="function" and((stringDump and pcallFn(stringDump,rawgetFn(state[2],'__call')))or(debugInfo and debugInfo(rawgetFn(state[2],'__call'),'s')~='[C]')))or(typeFn(rawgetFn(state[2],'__pairs'))=="function" and((stringDump and pcallFn(stringDump,rawgetFn(state[2],'__pairs')))or(debugInfo and debugInfo(rawgetFn(state[2],'__pairs'),'s')~='[C]')))then
                     score=mixScore(score,879171)
                end 
                if rawgetFn(state[2],'__call')~=nil or rawgetFn(state[2],'__newindex')~=nil or rawgetFn(state[2],'__pairs')~=nil or rawgetFn(state[2],'__len')~=nil or rawgetFn(state[2],'__tostring')~=nil then
                     score=mixScore(score,879171)
                end 
                if typeFn(state[3])=="table" and environment['print']~=nil and not rawequalFn(rawgetFn(environment,'print')or rawgetFn(state[3],'print'),environment['print'])then
                     score=mixScore(score,879171)
                end 
            elseif state[2]==nil then

                if environment['print']~=nil and not rawequalFn(rawgetFn(environment,'print'),environment['print'])then
                     score=mixScore(score,879171)
                end 
                if environment['game']~=nil and not rawequalFn(rawgetFn(environment,'game'),environment['game'])then
                     score=mixScore(score,879171)
                end 
                if environment['tostring']~=nil and not rawequalFn(rawgetFn(environment,'tostring'),environment['tostring'])then
                     score=mixScore(score,879171)
                end 
            end
    state[4],state[5]={},{}
    state[6]=pcallFn(function()
                environment[state[4]]=state[5]environment['AeEXrNV']=state[5]
            end)
            if not state[6]or not rawequalFn(rawgetFn(environment,state[4]),state[5])or not rawequalFn(environment[state[4]],state[5])or not rawequalFn(rawgetFn(environment,'AeEXrNV'),state[5])or not rawequalFn(environment['AeEXrNV'],state[5])then
                 score=mixScore(score,879171)
            end
    pcallFn(function()
                environment[state[4]]=nil environment['AeEXrNV']=nil 
            end)
        end 
        if typeFn(environment['getgenv'])=="function" then
             state[7],state[8]=pcallFn(environment['getgenv'])
            if not state[7]or typeFn(state[8])~="table" then
                 score=mixScore(score,879171)
            elseif state[8]['j58pK9I2sUx9C']~=nil or state[8]['iJG08IMfFYX']~=nil then
                 score=mixScore(score,879171)
            end 
        end 
        if environment['j58pK9I2sUx9C']~=nil or environment['iJG08IMfFYX']~=nil or environment['eTPG']~=nil or environment['VNUGBer6hjnrP1']~=nil or environment['yzFivMG']~=nil or environment['Z1dl']~=nil or environment['wbVtKirfWj']~=nil or environment['kUSCYVw']~=nil then
             score=mixScore(score,879171)
        end 
        if typeFn(environment['_G'])=="table" and(environment['_G']['wbVtKirfWj']~=nil or environment['_G']['kUSCYVw']~=nil)then
             score=mixScore(score,879171)
        end 
        if typeFn(environment['string'])=="table" and(not rawequalFn(environment['string']['byte'],stringLib.byte)or not rawequalFn(environment['string']['sub'],stringLib.sub))then
             score=mixScore(score,879171)
        end 
        if typeFn(environment['math'])=="table" and not rawequalFn(environment['math']['floor'],mathLib.floor)then
             score=mixScore(score,879171)
        end 
        if environment['rawget']~=nil and not rawequalFn(environment['rawget'],rawgetFn)then
             score=mixScore(score,879171)
        end 
        if environment['rawequal']~=nil and not rawequalFn(environment['rawequal'],rawequalFn)then
             score=mixScore(score,879171)
        end 
    else
         score=mixScore(score,879171)
    end
    state[38]=environment['setmetatable']
    if typeFn(state[38])=="function" then
         state[39]={}
    state[40]={['__index']=function(an,S6)

            if S6=='HpU1Z6ly'then

                return 52733 
            end 
            return nil 
        end}
    state[7]=pcallFn(state[38],state[39],state[40])
        if not state[7]or state[39]['HpU1Z6ly']~=52733 or rawgetFn(state[39],'HpU1Z6ly')~=nil or(getmetatableFn and not rawequalFn(getmetatableFn(state[39]),state[40]))then
             score=mixScore(score,879171)
        end 
    end
    state[7],state[8],state[13],state[14]=pcallFn(function(an,S6)

        return S6,an,an+S6 
    end,354,324)
    if not state[7]or state[8]~=324 or state[13]~=354 or state[14]~=678 then
         score=mixScore(score,289641)
    end
    state[41]=environment['_G']
    if environment['getgenv']==nil and typeFn(state[41])=="table" then
         state[2]=getmetatableFn and getmetatableFn(state[41])
        if typeFn(state[2])=="table" then

            if(typeFn(rawgetFn(state[2],'__index'))=="function" and((stringDump and pcallFn(stringDump,rawgetFn(state[2],'__index')))or(debugInfo and debugInfo(rawgetFn(state[2],'__index'),'s')~='[C]')))or(typeFn(rawgetFn(state[2],'__newindex'))=="function" and((stringDump and pcallFn(stringDump,rawgetFn(state[2],'__newindex')))or(debugInfo and debugInfo(rawgetFn(state[2],'__newindex'),'s')~='[C]')))or(typeFn(rawgetFn(state[2],'__call'))=="function" and((stringDump and pcallFn(stringDump,rawgetFn(state[2],'__call')))or(debugInfo and debugInfo(rawgetFn(state[2],'__call'),'s')~='[C]')))or(typeFn(rawgetFn(state[2],'__pairs'))=="function" and((stringDump and pcallFn(stringDump,rawgetFn(state[2],'__pairs')))or(debugInfo and debugInfo(rawgetFn(state[2],'__pairs'),'s')~='[C]')))then
                 score=mixScore(score,46772)
            end 
            if rawgetFn(state[2],'__newindex')~=nil or rawgetFn(state[2],'__call')~=nil or rawgetFn(state[2],'__pairs')~=nil then
                 score=mixScore(score,46772)
            end 
        end 
        if state[41]['string']~=nil and stringLib~=nil and not rawequalFn(state[41]['string'],stringLib)then
             score=mixScore(score,46772)
        end 
        if state[41]['math']~=nil and mathLib~=nil and not rawequalFn(state[41]['math'],mathLib)then
             score=mixScore(score,46772)
        end 
    end
    state[9]=environment['game']
    if state[9]~=nil then

        if typeFn(state[9])~='userdata'then
             score=mixScore(score,853841)
        end 
        if not typeofFn or typeofFn(state[9])~='Instance'then
             score=mixScore(score,853841)
        end 
        if getmetatableFn then
             state[2]=getmetatableFn(state[9])
            if state[2]~='The metatable is locked'then
                 score=mixScore(score,853841)
            end 
        end
    state[7],state[8]=pcallFn(function()

            return state[9]['ClassName']
        end)
        if not state[7]or state[8]~='DataModel'then
             score=mixScore(score,853841)
        end
    state[10]=environment['workspace']
        if state[10]~=nil then

            if typeFn(state[10])~='userdata'or(typeofFn and typeofFn(state[10])~='Instance')or(getmetatableFn and getmetatableFn(state[10])~='The metatable is locked')then
                 score=mixScore(score,853841)
            end
    state[7],state[8]=pcallFn(function()

                return(state[9]==state[10]['Parent'])and(state[9]['GetService'](state[9],'Workspace')==state[10])
            end)
            if not state[7]or not state[8]then
                 score=mixScore(score,853841)
            end
    state[7],state[11]=pcallFn(function()

                return state[9]['GetService'](state[9],'RunService')
            end)
            if state[7]and state[11]~=nil and(typeFn(state[11])~='userdata'or state[11]['Parent']~=state[9])then
                 score=mixScore(score,853841)
            end 
        end
    state[12]=function(an)

            if typeFn(an)~="string" or#an<4 then
                 score=mixScore(score,72152)
            end 
            return an 
        end 
        if xpcallFn then

            if xpcallFn(function()

                return state[9]['dcvJu']
            end,state[12])then
                 score=mixScore(score,853841)
            end 
            if xpcallFn(function()

                return state[9]['YcB8WwkHzvM'](state[9])
            end,state[12])then
                 score=mixScore(score,853841)
            end 
        else

            if pcallFn(function()

                return state[9]['dcvJu']
            end)then
                 score=mixScore(score,853841)
            end 
            if pcallFn(function()

                return state[9]['YcB8WwkHzvM'](state[9])
            end)then
                 score=mixScore(score,853841)
            end 
        end
    state[42]=environment['Instance']
        if state[42]~=nil and state[42]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an,S6)

                    if typeFn(an)~='userdata'or(typeofFn and typeofFn(an)~='Instance')or(getmetatableFn and getmetatableFn(an)~='The metatable is locked')then

                        return false 
                    end 
                    if not an['IsA'](an,'Folder')or an['IsA'](an,'Part')or an['FindFirstChild'](an,'dcvJu')~=nil then

                        return false 
                    end
    S6['Name']='r0xY'S6['Value']=true S6['Parent']=an 
                    if S6['Value']~=true or#an['GetChildren'](an)~=1 or an['FindFirstChild'](an,'r0xY')~=S6 or not S6['IsDescendantOf'](S6,an)then
                         an['Destroy'](an)
                        return false 
                    end
    an['Destroy'](an)
                    if S6['Parent']~=nil or pcallFn(function()
                        an['Parent']=state[9]
                    end)then

                        return false 
                    end 
                    return true 
                end)(state[42]['new']('Folder'),state[42]['new']('BoolValue'))
            end)
            if not state[7]or state[8]~=true then
                 score=mixScore(score,853841)
            end 
        end 
        if osClock then
             state[13]=osClock()
            for index=1,160 do
                 state[8]=state[9]['ClassName']
            end
    state[14]=osClock()-state[13]state[13]=osClock()
            for index=1,160 do
                 state[8]=index 
            end
    state[15]=osClock()-state[13]
            if state[14]>0.45 and state[14]>state[15]*320+0.25 then
                 score=mixScore(score,72152)
            end 
        end 
    end
    state[43]=environment['Vector3']
    if state[43]~=nil and state[43]['new']~=nil then
         state[7],state[8]=pcallFn(function()

            return(function(an)

                if typeFn(an)=="table" or(typeofFn and typeofFn(an)~='Vector3')then

                    return false 
                end 
                return an['Magnitude']==5 and(an+state[43]['new'](1,2,3))['Y']==6 and an['Dot'](an,state[43]['new'](2,5,0))==26 
            end)(state[43]['new'](3,4,0))
        end)
        if not state[7]or state[8]~=true then
             score=mixScore(score,853841)
        end 
    end
    state[44]=environment['CFrame']
    if state[44]~=nil and state[44]['new']~=nil and state[43]~=nil then
         state[7],state[8]=pcallFn(function()

            return(function(an)

                if typeFn(an)~='userdata'or(typeofFn and typeofFn(an)~='CFrame')then

                    return false 
                end 
                return(function(S6)

                    return S6['X']==5 and S6['Y']==7 and S6['Z']==9 
                end)(an['PointToWorldSpace'](an,state[43]['new'](4,5,6)))
            end)(state[44]['new'](1,2,3))
        end)
        if not state[7]or state[8]~=true then
             score=mixScore(score,853841)
        end 
    end
    state[45]=environment['Color3']
    if state[45]~=nil and state[45]['fromRGB']~=nil then
         state[7],state[8]=pcallFn(function()

            return(function(an)

                if typeFn(an)~='userdata'or(typeofFn and typeofFn(an)~='Color3')then

                    return false 
                end 
                return an['R']==1 and an['G']==0 and an['B']>0.49 and an['B']<0.51 
            end)(state[45]['fromRGB'](255,0,128))
        end)
        if not state[7]or state[8]~=true then
             score=mixScore(score,853841)
        end 
    end
    state[46]=environment['UDim2']
    if state[46]~=nil and state[46]['new']~=nil then
         state[7],state[8]=pcallFn(function()

            return(function(an)

                if typeFn(an)~='userdata'or(typeofFn and typeofFn(an)~='UDim2')then

                    return false 
                end 
                return an['X']['Scale']==0.25 and an['X']['Offset']==10 and an['Y']['Scale']==0.5 and an['Y']['Offset']==20 
            end)(state[46]['new'](0.25,10,0.5,20))
        end)
        if not state[7]or state[8]~=true then
             score=mixScore(score,853841)
        end 
    end 
    if state[9]~=nil and state[42]~=nil and state[42]['new']~=nil then
         state[7],state[8]=pcallFn(function()

            return(function(an,S6)
                an['Value']=3.2 
                if an['Value']~=3 then
                     an['Destroy'](an)S6['Destroy'](S6)
                    return false 
                end
    an['SetAttribute'](an,'r0xY',77)
                if an['GetAttribute'](an,'r0xY')~=77 then
                     an['Destroy'](an)S6['Destroy'](S6)
                    return false 
                end 
                if pcallFn(function()
                    S6['Value']={}
                end)then
                     an['Destroy'](an)S6['Destroy'](S6)
                    return false 
                end
    state[47]=an['Changed']
                if(typeofFn and typeofFn(state[47])~='RBXScriptSignal')then
                     an['Destroy'](an)S6['Destroy'](S6)
                    return false 
                end
    state[48]=state[47]['Connect'](state[47],function()

                    end)
                if(typeofFn and typeofFn(state[48])~='RBXScriptConnection')or state[48]['Connected']~=true then
                     an['Destroy'](an)S6['Destroy'](S6)
                    return false 
                end
    state[48]['Disconnect'](state[48])
                if state[48]['Connected']~=false then
                     an['Destroy'](an)S6['Destroy'](S6)
                    return false 
                end
    an['Destroy'](an)S6['Destroy'](S6)
                return true 
            end)(state[42]['new']('IntValue'),state[42]['new']('StringValue'))
        end)
        if not state[7]or state[8]~=true then
             score=mixScore(score,853841)
        end 
    end 
    if state[43]~=nil and state[43]['new']~=nil then
         state[7],state[8]=pcallFn(function()

            return(function(an)

                return an['X']==0 and an['Y']==0 and an['Z']==1 
            end)(state[43]['new'](1,0,0)['Cross'](state[43]['new'](1,0,0),state[43]['new'](0,1,0)))
        end)
        if not state[7]or state[8]~=true then
             score=mixScore(score,853841)
        end 
    end
    state[49]=environment['Rect']
    if state[49]~=nil and state[49]['new']~=nil then
         state[7],state[8]=pcallFn(function()

            return(function(an)

                return an['Width']==4 and an['Height']==6 
            end)(state[49]['new'](1,2,5,8))
        end)
        if not state[7]or state[8]~=true then
             score=mixScore(score,853841)
        end 
    end
    state[50]=environment['NumberRange']
    if state[50]~=nil and state[50]['new']~=nil then
         state[7],state[8]=pcallFn(function()

            return(function(an)

                return an['Min']==2 and an['Max']==7 
            end)(state[50]['new'](2,7))
        end)
        if not state[7]or state[8]~=true then
             score=mixScore(score,853841)
        end 
    end
    state[77]=0 
    if debugInfo then
         state[51]={stringLib.byte,stringLib.sub,mathLib.floor}
        for index=1,3 do

            if debugInfo(state[51][index],'s')~='[C]'then
                 score=mixScore(score,836574)
            end 
        end 
        if state[9]~=nil then
             state[52]={state[43]and state[43]['new'],state[44]and state[44]['new'],state[45]and state[45]['fromRGB'],state[46]and state[46]['new'],state[42]and state[42]['new'],environment['DateTime']and environment['DateTime']['fromUnixTimestamp']}
            for index=1,6 do

                if state[52][index]~=nil and debugInfo(state[52][index],'s')~='[C]'then
                     state[77]=state[77]+1 
                end 
            end 
        end 
    end 
    if state[9]~=nil then

        if not state[9]['IsA'](state[9],'ServiceProvider')or state[9]['IsA'](state[9],'Workspace')then
             state[77]=state[77]+2 
        end 
        if state[42]~=nil and state[42]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an,S6)
                    an['Parent']=S6 
                    if pcallFn(function()
                        S6['Parent']=an 
                    end)then
                         S6['Destroy'](S6)
                        return false 
                    end
    an['Archivable']=false 
                    if an['Clone'](an)~=nil then
                         S6['Destroy'](S6)
                        return false 
                    end
    an['Archivable']=true state[53]=an['Clone'](an)
                    if state[53]==nil or state[53]==an or not state[53]['IsA'](state[53],'Folder')then
                         S6['Destroy'](S6)
                        return false 
                    end
    state[53]['Destroy'](state[53])S6['Destroy'](S6)
                    return true 
                end)(state[42]['new']('Folder'),state[42]['new']('Folder'))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[44]~=nil and state[44]['Angles']~=nil and state[43]~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)

                    if selectFn('#',an['GetComponents'](an))~=12 then

                        return false 
                    end
    state[54]=an['PointToWorldSpace'](an,state[43]['new'](10,0,0))
                    if not(state[54]['X']>2.99 and state[54]['X']<3.01 and state[54]['Y']>3.99 and state[54]['Y']<4.01 and state[54]['Z']>-5.01 and state[54]['Z']<-4.99)then

                        return false 
                    end
    state[55]=an*an['Inverse'](an)
                    return state[55]['Position']['Magnitude']<0.01 
                end)(state[44]['new'](3,4,5)*state[44]['Angles'](0,1.5707963267948966,0))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[56]=environment['Enum']
        if state[56]~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an,S6)

                    if(typeofFn and typeofFn(S6['Quint'])~='EnumItem')or S6['Linear']['Value']~=0 or#S6['GetEnumItems'](S6)<10 then

                        return false 
                    end
    state[57]=state[56]['EasingDirection']state[58]=an['GetValue'](an,0.25,S6['Quad'],state[57]['In'])state[59]=an['GetValue'](an,0.5,S6['Cubic'],state[57]['Out'])state[60]=an['GetValue'](an,0.5,S6['Quart'],state[57]['In'])state[61]=an['GetValue'](an,0.5,S6['Quint'],state[57]['Out'])
                    return state[58]>0.062 and state[58]<0.063 and state[59]>0.874 and state[59]<0.876 and state[60]>0.062 and state[60]<0.063 and state[61]>0.968 and state[61]<0.97 
                end)(state[9]['GetService'](state[9],'TweenService'),state[56]['EasingStyle'])
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[62]=environment['Ray']
        if state[62]~=nil and state[62]['new']~=nil and state[43]~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)
                    state[63]=an['ClosestPoint'](an,state[43]['new'](3,5,4))state[64]=an['Distance'](an,state[43]['new'](3,5,4))
                    return state[63]['X']>-0.01 and state[63]['X']<0.01 and state[63]['Y']>4.99 and state[63]['Y']<5.01 and state[63]['Z']>-0.01 and state[63]['Z']<0.01 and state[64]>4.99 and state[64]<5.01 
                end)(state[62]['new'](state[43]['new'](0,0,0),state[43]['new'](0,10,0)))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[65]=environment['BrickColor']
        if state[65]~=nil and state[65]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return state[65]['new'](21)['Name']=='Bright red'and state[65]['new']('Really red')['Number']==1004 
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[45]~=nil and state[45]['fromRGB']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)
                    state[66],state[67],state[68]=an['ToHSV'](an)
                    return state[66]>0.08 and state[66]<0.09 and state[67]>0.99 and state[68]>0.99 
                end)(state[45]['fromRGB'](255,128,0))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[7],state[8]=pcallFn(function()

            return(function(an)
                state[69],state[70]=an['GenerateGUID'](an,true),an['GenerateGUID'](an,true)
                if typeFn(state[69])~="string" or#state[69]~=38 or state[69]==state[70]or stringLib.sub(state[69],1,1)~='{'or stringLib.sub(state[69],38,38)~='}'then

                    return false 
                end
    state[71]=an['JSONDecode'](an,'{"a":7,"b":true,"c":null,"debugLibrary":"A\\u0042"}')
                return typeFn(state[71])=="table" and state[71]['a']==7 and state[71]['b']==true and state[71]['c']==nil and state[71]['debugLibrary']=='AB'
            end)(state[9]['GetService'](state[9],'HttpService'))
        end)
        if not state[7]or state[8]~=true then
             state[77]=state[77]+1 
        end 
        if state[43]~=nil and state[44]~=nil and state[44]['lookAt']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)

                    return an['LookVector']['Z']<-0.99 and an['UpVector']['Y']>0.99 
                end)(state[44]['lookAt'](state[43]['new'](0,0,0),state[43]['new'](0,0,-10)))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[74]=environment['NumberSequence']
        if state[74]~=nil and state[74]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)

                    return(typeofFn==nil or typeofFn(an)=='NumberSequence')and#an['Keypoints']==2 and an['Keypoints'][1]['Value']==0.25 and an['Keypoints'][2]['Value']==0.75 
                end)(state[74]['new'](0.25,0.75))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[75]=environment['ColorSequence']
        if state[75]~=nil and state[75]['new']~=nil and state[45]~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)

                    return(typeofFn==nil or typeofFn(an)=='ColorSequence')and#an['Keypoints']==2 and an['Keypoints'][1]['Value']['R']==1 and an['Keypoints'][2]['Value']['B']==1 
                end)(state[75]['new'](state[45]['fromRGB'](255,0,0),state[45]['fromRGB'](0,0,255)))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[76]=environment['Region3']
        if state[76]~=nil and state[76]['new']~=nil and state[43]~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)

                    return(typeofFn==nil or typeofFn(an)=='Region3')and an['Size']['X']==4 and an['Size']['Y']==6 and an['Size']['Z']==8 and an['CFrame']['X']==3 and an['CFrame']['Y']==5 and an['CFrame']['Z']==7 
                end)(state[76]['new'](state[43]['new'](1,2,3),state[43]['new'](5,8,11)))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[45]~=nil then
             state[7],state[8]=pcallFn(function()

                return state[45]['fromHex']('#FF8000')['ToHex'](state[45]['fromHex']('#FF8000'))=='ff8000'and state[45]['fromHSV'](0,1,1)['R']==1 and state[45]['fromHSV'](0,1,1)['G']==0 
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[43]~=nil and state[44]~=nil then
             state[7],state[8]=pcallFn(function()

                return state[43]['one']['X']==1 and state[43]['xAxis']['Cross'](state[43]['xAxis'],state[43]['yAxis'])['Z']==1 and state[44]['identity']['Position']['Magnitude']==0 and state[44]['fromAxisAngle'](state[43]['yAxis'],0)['Position']['Magnitude']==0 
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[46]~=nil then
             state[7],state[8]=pcallFn(function()

                return state[46]['fromScale'](0.25,0.75)['X']['Scale']==0.25 and state[46]['fromOffset'](14,28)['Y']['Offset']==28 
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[42]~=nil and state[42]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an,S6)
                    an['Name']='r0xY'S6['Parent']=an 
                    if S6['FindFirstAncestor'](S6,'r0xY')~=an or S6['FindFirstAncestorOfClass'](S6,'Folder')~=an then
                         an['Destroy'](an)
                        return false 
                    end
    an['ClearAllChildren'](an)
                    if#an['GetChildren'](an)~=0 then
                         an['Destroy'](an)
                        return false 
                    end
    an['Destroy'](an)
                    return true 
                end)(state[42]['new']('Folder'),state[42]['new']('Folder'))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[78]=environment['Vector2int16']state[79]=environment['Region3int16']state[80]=environment['Vector3int16']
        if state[78]==nil or state[79]==nil or state[80]==nil then
             state[77]=state[77]+1 
        else
             state[7],state[8]=pcallFn(function()

                return state[78]['new'](7,9)['X']==7 and state[78]['new'](7,9)['Y']==9 and state[79]['new'](state[80]['new'](1,2,3),state[80]['new'](4,5,6))['Max']['Z']==6 
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[81]=environment['UDim']
        if state[81]~=nil and state[81]['new']~=nil then

            if pcallFn(function()

                return state[81]['new'](1,2)['dcvJu']
            end)then
                 state[77]=state[77]+1 
            end 
        end 
        if state[43]~=nil and state[43]['new']~=nil then

            if pcallFn(function()

                return state[43]['new'](1,2,3)['dcvJu']
            end)then
                 state[77]=state[77]+1 
            end 
        end 
        if state[42]~=nil and state[42]['new']~=nil then
             state[82]=0 pcallFn(function()

                return(function(an,S6)
                    state[83]=an['ChildAdded']['Connect'](an['ChildAdded'],function()
                        state[82]=1 
                    end)state[84]=S6['Event']['Connect'](S6['Event'],function()
                        state[82]=1 
                    end)
                    if state[83]~=nil then
                         pcallFn(function()
                            state[83]['Disconnect'](state[83])
                        end)
                    end 
                    if state[84]~=nil then
                         pcallFn(function()
                            state[84]['Disconnect'](state[84])
                        end)
                    end
    an['Destroy'](an)S6['Destroy'](S6)
                end)(state[42]['new']('Folder'),state[42]['new']('BindableEvent'))
            end)
            if state[82]~=0 then
                 score=mixScore(score,72152)
            end 
            if state[11]~=nil then
                 state[82]=0 pcallFn(function()
                    state[85]=state[11]['Heartbeat']['Connect'](state[11]['Heartbeat'],function()
                        state[82]=1 
                    end)
                    if state[85]~=nil then
                         pcallFn(function()
                            state[85]['Disconnect'](state[85])
                        end)
                    end 
                end)
                if state[82]~=0 then
                     score=mixScore(score,72152)
                end 
            end 
        end
    state[86]=environment['task']
        if typeFn(state[86])=="table" and typeFn(state[86]['delay'])=="function" then
             state[82]=0 state[7],state[8]=pcallFn(state[86]['delay'],86400,function()
                state[82]=1 
            end)
            if state[82]~=0 then
                 score=mixScore(score,72152)
            end 
            if state[7]and state[8]~=nil and typeFn(state[86]['cancel'])=="function" then
                 pcallFn(state[86]['cancel'],state[8])
            end 
        end
    state[7],state[8]=pcallFn(function()

            return state[9]['GetService'](state[9],'Players')
        end)
        if state[7]and state[8]~=nil then
             state[87]=state[8]['LocalPlayer']
            if state[87]~=nil then
                 state[7],state[8]=pcallFn(function()

                    return state[87]['Name']=='Player'and(state[87]['UserId']==98765432 or state[87]['UserId']==1 or state[87]['UserId']==12345678 or state[87]['UserId']==123456 or state[87]['UserId']==0)
                end)
                if state[7]and state[8]==true then
                     score=mixScore(score,72152)
                end 
            end 
        end 
        if state[42]~=nil and state[42]['new']~=nil and pcallFn(state[42]['new'],'dcvJu')then
             score=mixScore(score,853841)
        end 
        if pcallFn(function()

            return state[9]['GetService'](state[9],'YcB8WwkHzvM')
        end)then
             score=mixScore(score,853841)
        end
    state[88]=environment['DateTime']
        if state[88]==nil or state[88]['fromUnixTimestamp']==nil then
             state[77]=state[77]+1 
        else
             state[7],state[8]=pcallFn(function()

                return state[88]['fromUnixTimestamp'](1700000000)['ToIsoDate'](state[88]['fromUnixTimestamp'](1700000000))=='2023-11-14T22:13:20Z'
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[42]~=nil and state[42]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an,S6)
                    an['AddTag'](an,S6,'r0xY')
                    if not an['HasTag'](an,S6,'r0xY')then
                         S6['Destroy'](S6)
                        return false 
                    end
    an['RemoveTag'](an,S6,'r0xY')
                    if an['HasTag'](an,S6,'r0xY')then
                         S6['Destroy'](S6)
                        return false 
                    end
    S6['Destroy'](S6)
                    return true 
                end)(state[9]['GetService'](state[9],'CollectionService'),state[42]['new']('Folder'))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[89]=environment['TweenInfo']
        if state[89]~=nil and state[89]['new']~=nil and state[56]~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)

                    return an['Time']==0.5 and an['RepeatCount']==2 and an['Reverses']==true and an['DelayTime']>0.09 and an['DelayTime']<0.11 
                end)(state[89]['new'](0.5,state[56]['EasingStyle']['Quad'],state[56]['EasingDirection']['Out'],2,true,0.1))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[90]=environment['PhysicalProperties']
        if state[90]~=nil and state[90]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)

                    return an['Density']==2 and an['Friction']==0.5 and an['Elasticity']==0.25 
                end)(state[90]['new'](2,0.5,0.25,1,1))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[91]=environment['RaycastParams']
        if state[91]~=nil and state[91]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an)
                    an['IgnoreWater']=true 
                    return(typeofFn==nil or typeofFn(an)=='RaycastParams')and an['IgnoreWater']==true 
                end)(state[91]['new']())
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if environment['getgenv']~=nil and state[11]~=nil then
             state[7],state[8]=pcallFn(function()

                return state[11]['IsClient'](state[11])==true and state[11]['IsServer'](state[11])==false 
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if mathLib and mathLib['noise']then
             state[7],state[8]=pcallFn(function()

                return(function(an,S6)

                    return an==S6 and an>=-1.5 and an<=1.5 and an~=0 
                end)(mathLib['noise'](0.5,0.25,0.75),mathLib['noise'](0.5,0.25,0.75))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end
    state[116]=environment['Random']
        if state[116]~=nil and state[116]['new']~=nil then
             state[7],state[8]=pcallFn(function()

                return(function(an,S6)

                    return an['NextInteger'](an,1,1000000)==S6['NextInteger'](S6,1,1000000)and an['NextInteger'](an,1,1000000)==S6['NextInteger'](S6,1,1000000)
                end)(state[116]['new'](1337),state[116]['new'](1337))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[65]~=nil and state[65]['palette']~=nil then
             state[7],state[8]=pcallFn(function()

                return state[65]['palette'](0)['Number']~=state[65]['palette'](1)['Number']
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if bufferCreate and bufferLib and bufferLib['writef32']and bufferLib.readu32 then
             state[7],state[8]=pcallFn(function()

                return(function(an)
                    bufferLib['writef32'](an,0,1.5)
                    return(function(S6)

                        if bufferWriteF64 then
                             bufferWriteF64(an,0,0,4)
                        end 
                        return S6==1069547520 
                    end)(bufferLib.readu32(an,0))
                end)(bufferCreate(4))
            end)
            if not state[7]or state[8]~=true then
                 state[77]=state[77]+1 
            end 
        end 
        if state[77]>=3 then
             score=mixScore(score,853841)
        end 
    end
    state[16]={environment['print'],environment['warn'],environment['error'],environment['tostring'],environment['tonumber'],environment['loadstring'],environment['require'],environment['HttpGet'],environment['request'],environment['rawset'],environment['getmetatable'],environment['setmetatable'],environment['ipairs']}
    for index=1,13 do
         candidate=state[16][index]
        if candidate~=nil then

            if typeFn(candidate)~="function" then
                 score=mixScore(score,937065)
            end 
            if environment['getgenv']==nil then

                if stringDump then

                    if pcallFn(stringDump,candidate)then
                         score=mixScore(score,937065)
                    end 
                end 
                if debugInfo then
                     state[7],state[8]=debugInfo(candidate,'sl')
                    if state[7]~='[C]'or state[8]~=-1 then
                         score=mixScore(score,937065)
                    end 
                end 
            end 
        end 
    end 
    if environment['getgenv']==nil then

        if environment['getprotos']~=nil or environment['getconstants']~=nil or environment['getupvalues']~=nil or environment['getgc']~=nil or environment['hookfunction']~=nil or environment['hookmetamethod']~=nil or environment['clonefunction']~=nil then
             score=mixScore(score,716394)
        end 
        if debugInfo then
             state[37]=function()

                return debugInfo(1,'a')
            end
    state[7],state[8]=state[37]()
            if state[7]~=0 or state[8]~=false then
                 score=mixScore(score,762873)
            end 
        end 
        if debugLibrary and typeFn(debugLibrary)=="table" then
             state[25]={debugLibrary['getupvalue'],debugLibrary['setupvalue'],debugLibrary['getlocal'],debugLibrary['setlocal'],debugLibrary['getinfo'],debugLibrary['getproto'],debugLibrary['getprotos'],debugLibrary['getconstants'],debugLibrary['getupvalues'],debugLibrary['getregistry']}
            for index=1,10 do
                 candidate=state[25][index]
                if candidate~=nil then

                    if typeFn(candidate)~="function" then
                         score=mixScore(score,716394)
                    end 
                    if stringDump and pcallFn(stringDump,candidate)then
                         score=mixScore(score,716394)
                    end 
                    if debugInfo then
                         state[7],state[8]=debugInfo(candidate,'sl')
                        if state[7]~='[C]'or state[8]~=-1 then
                             score=mixScore(score,716394)
                        end 
                    end 
                end 
            end 
            if debugLibrary['getprotos']~=nil or debugLibrary['getproto']~=nil or debugLibrary['getconstants']~=nil then
                 score=mixScore(score,762873)
            end 
        end 
    end 
    if environment['getgenv']==nil then
         state[20]=environment['coroutine']state[20]=state[20]and state[20]['wrap']
        if state[20]and typeFn(state[20])=="function" then

            if debugInfo then
                 state[7],state[8]=debugInfo(state[20],'sl')
                if state[7]~='[C]'or state[8]~=-1 then
                     score=mixScore(score,863766)
                end 
            end
    state[21]=0 state[22]=function(index)
                state[21]=index 
                if index>=64 then

                    return index 
                end 
                return state[20](state[22])(index+1)
            end
    pcallFn(state[22],1)
            if state[21]<10 then
                 score=mixScore(score,863766)
            elseif state[21]>=30 and state[21]<64 and environment['tostring']then
                 state[23]=function(index)

                    if index<=0 then

                        return environment['tostring'](329687)
                    end 
                    return state[20](state[23])(index-1)
                end
    state[7],state[8]=pcallFn(state[23],state[21]-8)state[24]=0 
                if state[7]and typeFn(state[8])=="string" then

                    for index=1,#state[8]do
                         state[24]=state[24]+stringLib.byte(state[8],index)
                    end 
                end 
                if state[24]~=323 or(environment['getgenv']==nil and pcallFn(state[23],state[21]+12))then
                     score=mixScore(score,863766)
                end 
            end 
        end 
    end 
    if environment['getgenv']==nil then

        if debugInfo then
             state[26]=function()

                return debugInfo(1,'f')
            end
    state[27]=state[26]()
            if state[27]~=nil and not rawequalFn(state[27],state[26])then
                 score=mixScore(score,863766)
            end 
        end
    state[28]={stringLib,mathLib,bit32Lib,bufferLib,tableLib,osLib}
        for index=1,6 do
             state[29]=state[28][index]
            if typeFn(state[29])=="table" then

                if index<=4 and getmetatableFn and getmetatableFn(state[29])~=nil then
                     score=mixScore(score,46772)
                end 
                if nextFn and index<=4 then
                     key,value=nextFn(state[29])state[30]=0 
                    while key~=nil and state[30]<96 do
                         state[30]=state[30]+1 
                        if typeFn(value)=="function" then

                            if stringDump and pcallFn(stringDump,value)then
                                 score=mixScore(score,46772)
                            end 
                            if debugInfo then
                                 state[7],state[8]=debugInfo(value,'sl')
                                if state[7]~='[C]'or state[8]~=-1 then
                                     score=mixScore(score,46772)
                                end 
                            end 
                        end
    key,value=nextFn(state[29],key)
                    end 
                end 
            end 
        end 
    end 
    if bufferCreate and bufferWriteU8 and bufferReadF64 and bufferLib and bufferLib['readu8']then
         state[7],state[8]=pcallFn(function()

            return(function(an)
                bufferWriteU8(an,0,47)bufferWriteU8(an,1,184)bufferWriteU8(an,2,143)bufferWriteU8(an,3,95)
                return(function(S6)

                    if bufferWriteF64 then
                         bufferWriteF64(an,0,0,4)
                    end 
                    return S6 
                end)(bufferLib['readu8'](an,0)==47 and bufferLib['readu8'](an,3)==95 and stringLib.byte(bufferReadF64(an),2)==184)
            end)(bufferCreate(4))
        end)
        if not state[7]or not state[8]then
             score=mixScore(score,46772)
        end 
    end 
    if environment['getgenv']==nil then
         state[33],state[34]=environment['setfenv'],environment['getfenv']
        if typeFn(state[33])=="function" then

            if pcallFn(state[33],rawgetFn,{})or pcallFn(state[33],stringLib.byte,{})or pcallFn(state[33],stringLib.sub,{})then
                 score=mixScore(score,863766)
            end 
        end 
        if typeFn(state[34])=="function" then

            if pcallFn(state[34],99999)then
                 score=mixScore(score,863766)
            end 
        end 
    end 
    if tableIsFrozen and not tableIsFrozen(zo)then
         score=mixScore(score,863766)
    end
    state[7],state[8]=pcallFn(function()

        return stringLib.byte({})
    end)
    if state[7]or typeFn(state[8])~="string" or#state[8]<4 then
         score=mixScore(score,289641)
    end 
    if bit32Lib and bit32Lib['bxor']then
         state[7],state[8]=pcallFn(bit32Lib['bxor'],'x')
        if state[7]or typeFn(state[8])~="string" then
             score=mixScore(score,289641)
        end 
    end 
    if bufferReadF64 then
         state[7],state[8]=pcallFn(bufferReadF64,123)
        if state[7]or typeFn(state[8])~="string" then
             score=mixScore(score,289641)
        end 
    end
    state[2]=getmetatableFn and getmetatableFn(stringLib)
    if typeFn(state[2])=="table" and rawgetFn(state[2],'__call')~=nil then
         score=mixScore(score,289641)
    end
    state[35]=environment['error']
    if typeFn(state[35])=="function" then
         state[36]={}
    state[7],state[8]=pcallFn(state[35],state[36])
        if state[7]or not rawequalFn(state[8],state[36])then
             score=mixScore(score,289641)
        end 
    end 
    if(not rawequalFn(stringLib.byte,stringLib.byte))or rawequalFn(stringLib.byte,stringLib.sub)then
         score=mixScore(score,46772)
    end 
    if bitAnd(240,60)~=48 or bitOr(240,15)~=255 or bitLeftShift(1,4)~=16 or bitRightShift(256,4)~=16 or bitXor(165,90)~=255 then
         score=mixScore(score,42836)
    end
    state[93]=debugLibrary and debugLibrary['getinfo']state[92]=environment['getgenv']==nil and{stringLib.byte,stringLib.sub,stringLib.char,tableLib.concat,mathLib.floor,rawgetFn,rawequalFn,typeFn,selectFn,tonumberFn}
    or{stringLib.byte,stringLib.sub,mathLib.floor}
    for index=1,#state[92]do
         candidate=state[92][index]
        if candidate~=nil then

            if stringDump and pcallFn(stringDump,candidate)then
                 score=mixScore(score,836574)
            end 
            if debugInfo then

                if debugInfo(candidate,'s')~='[C]'then
                     score=mixScore(score,836574)
                end 
            elseif state[93]then
                 state[7],state[8]=pcallFn(state[93],candidate,'S')
                if state[7]and typeFn(state[8])=="table" and state[8]['what']~='C'then
                     score=mixScore(score,836574)
                end 
            end 
        end 
    end 
    if osClock then
         state[94]=osClock()state[95]=0 
        for index=1,256 do
             state[95]=(state[95]+index)%65536 
        end
    state[96]=osClock()
        if state[96]<state[94]or(state[96]-state[94])>0.65 then
             score=mixScore(score,72152)
        end 
    end 
    if environment['getgenv']==nil and xpcallFn and typeFn(state[35])=="function" then
         state[97]={}
    state[98]=0 state[99]=function(an)

            if debugInfo then

                if not rawequalFn(debugInfo(1,'f'),state[99])then
                     state[98]=1 
                end 
            end 
            return an 
        end
    state[7],state[8]=xpcallFn(function()
            state[35](state[97],0)
        end,state[99])
        if state[7]or not rawequalFn(state[8],state[97])or state[98]~=0 then
             score=mixScore(score,836574)
        end 
    end 
    if(1/0)~=(1/0) or(-(1/0))~=(-(1/0))or(0/0)==(0/0)then
         score=mixScore(score,762873)
    end 
    if mathLib and mathLib['sqrt']and mathLib['sin']and mathLib['cos']then
         state[100]=mathLib.floor(mathLib['sqrt'](2)*10000)+mathLib.floor(mathLib['sin'](1)*10000)+mathLib.floor(mathLib['cos'](1)*10000)
        if state[100]~=27959 then
             score=mixScore(score,762873)
        end 
    end 
    if selectFn('#',nil,1,nil)~=3 or stringLib.byte(stringLib.char(65,90),2)~=90 or(tableLib.concat and tableLib.concat({'a','b','c'},'-')~='a-b-c')then
         score=mixScore(score,762873)
    end 
    if getmetatableFn and getmetatableFn("")==nil then
         score=mixScore(score,762873)
    end
    state[101]=environment['rawset']state[102]=environment['setmetatable']
    if typeFn(state[101])=="function" and typeFn(state[102])=="function" then
         state[103]=0 state[104]={}
    state[105]={['__index']=function()
            state[103]=state[103]+1 
            return nil 
        end,['__newindex']=function()
            state[103]=state[103]+10 
        end}
    state[7]=pcallFn(state[102],state[104],state[105])
        if state[7]then
             state[101](state[104],'HpU1Z6ly',91)state[106]=rawgetFn(state[104],'HpU1Z6ly')
            if state[103]~=0 or state[106]~=91 or rawgetFn(state[104],'dcvJu')~=nil or state[103]~=0 then
                 score=mixScore(score,879171)
            end
    state[106]=state[104]['dcvJu']
            if state[103]~=1 then
                 score=mixScore(score,879171)
            end 
        end 
    end 
    if(stringLib and stringLib['j58pK9I2sUx9C']~=nil)or(mathLib and mathLib['iJG08IMfFYX']~=nil)or(tableLib and tableLib['eTPG']~=nil)then
         score=mixScore(score,879171)
    end 
    if pairsFn and nextFn then
         state[107]={['VNUGBer6hjnrP1']=13,['yzFivMG']=29}
    state[108]=0 
        for key,value in pairsFn(state[107])do
             state[108]=state[108]+value 
        end 
        if state[108]~=42 or rawequalFn({},{})then
             score=mixScore(score,879171)
        end 
    end 
    if state[9]~=nil then
         state[7],state[8]=pcallFn(function()

            return rawequalFn(state[9]['GetService'](state[9],'Players'),state[9]['GetService'](state[9],'Players'))and rawequalFn(state[9]['GetService'](state[9],'RunService'),state[9]['GetService'](state[9],'RunService'))
        end)
        if state[7]and state[8]==false then
             score=mixScore(score,853841)
        end 
    end 
    if environment['getgenv']==nil then

        if debugInfo then
             state[109]=0 state[110]=nil state[111]=nil state[111]=function()
                state[7],state[8]=debugInfo(1,'f'),debugInfo(2,'f')
                if not rawequalFn(state[7],state[111])or not rawequalFn(state[8],state[110])then
                     state[109]=1 
                end 
            end
    state[110]=function()
                state[111]()
                return 1 
            end
    state[110]()
            if state[109]~=0 then
                 score=mixScore(score,836574)
            end 
        elseif state[93]then
             state[109]=0 state[110]=nil state[111]=nil state[111]=function()
                state[7],state[8]=pcallFn(state[93],1,'f')state[13],state[14]=pcallFn(state[93],2,'f')
                if(state[7]and typeFn(state[8])=="table" and not rawequalFn(state[8]['func'],state[111]))or(state[13]and typeFn(state[14])=="table" and not rawequalFn(state[14]['func'],state[110]))then
                     state[109]=1 
                end 
            end
    state[110]=function()
                state[111]()
                return 1 
            end
    state[110]()
            if state[109]~=0 then
                 score=mixScore(score,836574)
            end 
        end 
    end 
    if debugLibrary and debugLibrary['gethook']then
         state[7],state[8]=pcallFn(debugLibrary['gethook'])
        if state[7]and state[8]~=nil then
             score=mixScore(score,597438)
        end 
    end 
    if environment['getgenv']==nil and typeFn(state[35])=="function" then
         state[112]={}
    state[7],state[8],state[13]=pcallFn(function()

            return pcallFn(function()
                state[35](state[112],0)
            end)
        end)
        if not state[7]or state[8]~=false or not rawequalFn(state[13],state[112])then
             score=mixScore(score,289641)
        end 
    end 
    if osClock then
         state[113]=osClock()state[114]=""
        for index=1,64 do
             state[114]=stringLib.sub(state[114]..stringLib.char(65+(index%26)),1,32)
        end
    state[115]=osClock()
        if state[115]<state[113]or(state[115]-state[113])>0.75 then
             score=mixScore(score,72152)
        end 
    end
    state[117]=environment['coroutine']
    if typeFn(state[117])=="table" and typeFn(state[117]['create'])=="function" and typeFn(state[117]['resume'])=="function" and typeFn(state[117]['yield'])=="function" and typeFn(state[117]['status'])=="function" then
         state[118]=state[117]['create'](function(an)
            an=state[117]['yield'](an+7)
            return an*3 
        end)
        if state[117]['status'](state[118])~='suspended'then
             score=mixScore(score,863766)
        end
    state[7],state[8]=state[117]['resume'](state[118],354)
        if not state[7]or state[8]~=361 or state[117]['status'](state[118])~='suspended'then
             score=mixScore(score,863766)
        end
    state[7],state[8]=state[117]['resume'](state[118],324)
        if not state[7]or state[8]~=972 or state[117]['status'](state[118])~='dead'then
             score=mixScore(score,863766)
        end 
    end 
    if typeFn(environment['string'])=="table" and stringLib.char~=nil and not rawequalFn(environment['string']['char'],stringLib.char)then
         score=mixScore(score,879171)
    end 
    if typeFn(environment['table'])=="table" and tableLib.concat~=nil and not rawequalFn(environment['table']['concat'],tableLib.concat)then
         score=mixScore(score,879171)
    end 
    if environment['getgenv']==nil and debugLibrary and typeFn(debugLibrary)=="table" and getmetatableFn and getmetatableFn(debugLibrary)~=nil then
         score=mixScore(score,836574)
    end
    return score
end


-- @hookclosure peak
local function checkDatatypeFingerprint(environment)
    local CFrameType = environment.CFrame
    local Vector3Type = environment.Vector3
    local RectType = environment.Rect

    if CFrameType == nil or Vector3Type == nil or RectType == nil then
        return false
    end

    local ok, fingerprint = pcallFn(function()
        local frame = CFrameType.new(9, 25, 8)
        local vector = Vector3Type.new(2, 11, 12)
        local transformed = frame:PointToWorldSpace(vector)
        local magnitude = Vector3Type.new(3, 4, 0).Magnitude
        local rect = RectType.new(1, 2, 20, 14)

        local base = mathLib.floor(transformed.X + 0.5) * 7
            + mathLib.floor(transformed.Y + 0.5) * 11
            + mathLib.floor(transformed.Z + 0.5) * 13
            + mathLib.floor(rect.Width + 0.5) * 17
            + mathLib.floor(rect.Height + 0.5) * 19
            + mathLib.floor(magnitude + 0.5)

        local first = (411 + base) % 2147483647
        local second = (mathLib.floor(rect.Width + 0.5) + mathLib.floor(rect.Height + 0.5)) * 13 + 7
        return (first * 411 + second) % 2147483647
    end)

    return ok and fingerprint == 699110
end

-- @hookclosure peak
local function detectTampering()
    local m = #typeFn(typeFn)
    local initialScore = bitXor(
        bitXor(365906155, m) + 2 * bitAnd(365906155, m) - m,
        bitXor(bitOr(248390619, m) + bitAnd(248390619, m) - m, 10189339)
    )

    local cleanScore = (initialScore * 20441
        + bitXor(
            bitXor(#typeFn(typeFn) * 21129, mathLib.floor(1000 / 3) * 611),
            stringLib.byte(typeFn(0), 1)
        )) % UINT32

    local currentScore = auditEnvironment(environment, initialScore)
    local fingerprintValid = checkDatatypeFingerprint(environment)

    return currentScore ~= cleanScore or not fingerprintValid, currentScore
end

return detectTampering
