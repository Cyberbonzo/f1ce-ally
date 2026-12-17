-- Automatic profile check and single-player progress. Keep the original manual menus intact.
if AllyF1Progress == nil then
  xmove("AllyF1Progress", {booted=false, hooks=setmetatable({}, {__mode="k"}), last=0})
end
local autos = AllyF1Progress
if type(graph) == "table" and not autos.booted and not os.getenv("F1CE_QR_START") then
  local outcome = rawget(graph, "outcome")
  if outcome and outcome ~= autos.hook then
    autos.hook = function(name)
      if name == "DoStartScreen" and not autos.booted then
        autos.booted = true
        print("AllySave: automatic profile check")
        return outcome("DoAutoLoadCheckPS3")
      end
      if name == "DoAutoLoadCheckPS3" or name == "NoInGameAtBoot" then autos.booted=true end
      return outcome(name)
    end
    rawset(graph, "outcome", autos.hook)
  end
end


local function progress(self, route)
  if not graph.is_top() or graph.transition() or self.mOutcomeSent or self.resetFunc then return end
  if autos.pending == nil then
    autos.pending = 12
    print("AllySave: ready " .. route)
  end
  if autos.pending <= 0 then return end
  autos.pending = autos.pending - 1
  if autos.pending>0 then return end
  local portal=g_MemoryCardPortal_GlobalData
  if not portal or portal.inMemoryCardPortal or not memCardMgrPS3.IsAutoSaveActive() then
    print("AllySave: not ready")
    return
  end
  if os.time()-autos.last < 4 then return end
  autos.last=os.time()
  if not os.getenv("F1CE_ALLY_PROGRESS") then return end
  memCardMgrPS3.doSaveProgressionHack()
  portal:SetupAction(portal.m_kSaveProfile,"","","MemStickErrorSaving_PS3")
  print("AllySave: progress " .. route)
  graph.outcome(route)
end
local function hook(gClassTextMenu)
if gClassTextMenu and gClassTextMenu.onUpdate and not autos.hooks[gClassTextMenu] then
  local update=gClassTextMenu.onUpdate
  gClassTextMenu.onUpdate=function(self)
    local r=update(self)
    local route
    if self.mMenuTitle=="MEN_CAR" then route="save"
    elseif self.updateSaveAndMemoryProfile and self.callbackSaveProgress then route="SaveProgress" end
    if route then
      if autos.pending~=0 then
        local ok,err=pcall(progress,self,route)
        if not ok then autos.pending=0; print("AllySave: " .. tostring(err)) end
      end
    elseif autos.pending~=nil then
      autos.pending=nil
    end
    return r
  end
  autos.hooks[gClassTextMenu]=true
end
end
hook(gClassTextMenu)
hook(gClassPauseMenu)
