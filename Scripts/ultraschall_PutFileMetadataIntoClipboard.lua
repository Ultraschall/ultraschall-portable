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

dofile(reaper.GetResourcePath().."/UserPlugins/ultraschall_api.lua")


retval, filename = reaper.GetUserFileNameForRead(reaper.GetExtState("Ultraschall", "Export_Metadata_Path"), "Choose file", "")
if retval==false then return end

filename=string.gsub(filename, "\\", "/")
path=filename:match("(.*/)")
reaper.SetExtState("Ultraschall", "Export_Metadata_Path", path, true)

source=reaper.PCM_Source_CreateFromFile(filename)
metadata, metadata1=reaper.GetMediaFileMetadata(source, "")

metadata_tab={}
for k in string.gmatch(metadata1.."\n", "(.-)\n") do
  retval, metadata_tab[k]=reaper.GetMediaFileMetadata(source, k)
end

chapters={}
for k, v in pairs(metadata_tab) do
  if k:match("CHAP")~=nil then
    local id=tonumber(k:match("CHAP(.*)"))
    chapters[id]={}
    chapters[id]["time"], chapters[id]["title"]=v:match("(.-):.-:(.*)")
    chapters[id]["time"]=tonumber(chapters[id]["time"])*0.001
    chapters[id]["time"]=reaper.format_timestr(chapters[id]["time"], "")
  end
end


final_metadata={}

for k,v in pairs(metadata_tab) do
  if k:match("CHAP")==nil and k:match("CTOC")==nil and k:match("APIC")==nil then
    final_metadata[k]=v
  end
end

retval=0
if metadata_tab["ID3:APIC"]~=nil then
  retval, cover_filename = reaper.JS_Dialog_BrowseForSaveFile("Save Cover Image", reaper.GetExtState("Ultraschall", "Export_Metadata_Path"), "", "")
  retval1, cover_filename_, cover_type, cover_description, cover_data, cover_filetype = ultraschall.Metadata_ExtractCover(filename)
  if cover_filename:match(".*%.(.*)")==cover_filetype then cover_filetype="" else cover_filetype="."..cover_filetype end
  ultraschall.WriteValueToFile(cover_filename..cover_filetype, cover_data)
end
if retval==0 then cover_filename="" else cover_filename="Stored cover-image at "..cover_filename..cover_filetype.."\n\n" end

Metadata="Metadata for file: "..filename.."\n"
for k,v in pairs(final_metadata) do
  Metadata=Metadata.."  "..k..": "..v.."\n"
end

if #chapters>0 then Metadata=Metadata.."\nChapters:\n" end

for i=1, #chapters do
  Metadata=Metadata.."  Chapter #"..i.." - Time: "..chapters[i]["time"].." - Title: "..chapters[i]["title"].."\n"
end


reaper.PCM_Source_Destroy(source)

reaper.CF_SetClipboard(Metadata)
reaper.MB("Metadata stored in clipboard."..cover_filename,"",0)
