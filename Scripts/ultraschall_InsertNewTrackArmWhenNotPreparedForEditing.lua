--[[
################################################################################
#
# Copyright (c) 2014-present Ultraschall (http://ultraschall.fm)
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
# THE SOFTWARE.
#
################################################################################
]]

reaper.Undo_BeginBlock()
dofile(reaper.GetResourcePath().."/UserPlugins/ultraschall_api.lua")

hwin={}
for i=0, reaper.CountTracks(0)-1 do
  hwin[reaper.GetMediaTrackInfo_Value(reaper.GetTrack(0, i), "I_RECINPUT")]=true
end
for i=0, #hwin+1 do
  if hwin[i]==nil then
    reaper.Main_OnCommand(40702, 0)
    reaper.SetMediaTrackInfo_Value(reaper.GetTrack(0, reaper.CountTracks(0)-1), "I_RECINPUT", i)
    reaper.GetSetMediaTrackInfo_String(reaper.GetTrack(0, reaper.CountTracks(0)-1), "P_NAME", "Device Input #"..(i+1), true)
    break
  end
  if reaper.GetNumAudioInputs()<=i+1 then
    --retval = reaper.MB("No Hardware Inputs available for a new track.\n\nDo you want to create a new track anyways?", "No additional hardware input-channel available.", 4)
    retval=6
    if retval==6 then 
      reaper.Main_OnCommand(40702, 0) 
      reaper.GetSetMediaTrackInfo_String(reaper.GetTrack(0, reaper.CountTracks(0)-1), "P_NAME", "Device Input #"..math.floor(reaper.GetMediaTrackInfo_Value(reaper.GetTrack(0, reaper.CountTracks(0)-1), "I_RECINPUT"))+1, true)
    end
    break
  end
end

retval, val = reaper.GetProjExtState(0, "Ultraschall", "PrepareAllTracksForEditingPerformed")

arm=""
if val=="" then
  tr=reaper.GetTrack(0, reaper.CountTracks(0)-1)
  reaper.SetTrackUIRecArm(tr, 1, 0)
  arm="armed "
end

reaper.Undo_EndBlock("Insert "..arm.."new track", 0)
