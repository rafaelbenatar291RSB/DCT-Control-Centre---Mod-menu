local G=require('DCTGame')
local M={serial=0,originals={}}
local cyan={R=.02,G=.72,B=.9,A=1}
local function new(class)
 M.serial=M.serial+1
 return StaticConstructObject(StaticFindObject('/Script/UMG.'..class),M.tree,FName('DCTGroup_'..M.serial))
end
local function place(obj,x,y,w,h)
 local slot=M.canvas:AddChildToCanvas(obj);slot:SetPosition({X=x,Y=y});slot:SetSize({X=w,Y=h});return slot
end
function M.clear()
 for _,old in ipairs(M.originals)do if G.valid(old.obj)then old.obj:SetRenderCustomDepth(old.depth);old.obj:SetCustomDepthStencilValue(old.stencil)end end
 M.originals={};M.group=nil
 if G.valid(M.widget)then M.widget:RemoveFromParent()end
 M.widget=nil;M.button=nil
end
local function create(group,actors,pc)
 M.clear();M.group=group;M.pc=pc
 local lib=StaticFindObject('/Script/UMG.Default__WidgetBlueprintLibrary')
 M.widget=lib:Create(pc,StaticFindObject('/Script/BaquSteamMPRuntime.BaquWidgetBase'),pc)
 assert(G.valid(M.widget),'Blueprint preview widget is unavailable')
 M.tree=StaticConstructObject(StaticFindObject('/Script/UMG.WidgetTree'),M.widget,FName('DCTGroupTree'))
 M.widget.WidgetTree=M.tree;M.canvas=new('CanvasPanel');M.tree.RootWidget=M.canvas;M.canvas:SetVisibility(4)
 M.lines={}
 for i=1,4 do local line=new('Border');line:SetBrushColor(cyan);line:SetVisibility(3);M.lines[i]={obj=line,slot=place(line,0,0,1,1)}end
 M.panel=new('Border');M.panel:SetBrushColor({R=.008,G=.018,B=.032,A=.97});M.panel:SetVisibility(3);M.panelSlot=place(M.panel,0,0,700,92)
 M.label=new('TextBlock');local caption=group.name..'  /  '..#actors..' placed objects'
 M.label:SetText(FText(caption));M.label:SetToolTipText(FText(caption));M.label:SetFontSize(15);M.label:SetAutoWrapText(false);M.label:SetTextOverflowPolicy(1);M.label:SetClipping(1)
 M.label:SetColorAndOpacity({SpecifiedColor=cyan,ColorUseRule=0});M.label:SetVisibility(3);M.labelSlot=place(M.label,0,0,380,32)
 M.button=new('Button');M.button:SetBackgroundColor({R=.2,G=.025,B=.035,A=1});M.buttonSlot=place(M.button,0,0,255,40)
 local text=new('TextBlock');text:SetText(FText('Remove blueprint  /  F7'));text:SetFontSize(15);M.button:SetContent(text)
 local lo={X=math.huge,Y=math.huge,Z=math.huge};local hi={X=-math.huge,Y=-math.huge,Z=-math.huge}
 local guide=StaticFindObject('/Script/AITycoon.Default__DCTGuideSettings');local stencil=G.valid(guide)and guide.TutorialOutlineStencil or 1
 local primitive=StaticFindObject('/Script/Engine.PrimitiveComponent')
 for _,actor in ipairs(actors)do
  local origin,extent={},{};actor:GetActorBounds(false,origin,extent,false)
  for _,axis in ipairs({'X','Y','Z'})do lo[axis]=math.min(lo[axis],origin[axis]-extent[axis]);hi[axis]=math.max(hi[axis],origin[axis]+extent[axis])end
  local components=actor:K2_GetComponentsByClass(primitive)
  for i=1,#components do local component=components[i]
   if type(component)=='userdata'then component=component:get()end
   if G.valid(component)then
    M.originals[#M.originals+1]={obj=component,depth=component.bRenderCustomDepth,stencil=component.CustomDepthStencilValue}
    component:SetCustomDepthStencilValue(stencil);component:SetRenderCustomDepth(true)
   end
  end
 end
 M.lo=lo;M.hi=hi
 M.widget:AddToViewport(9000)
end
function M.show(group,actors,pc)
 if #actors==0 then M.clear();return end
 if M.group~=group or not G.valid(M.widget)or not G.same(M.pc,pc)then create(group,actors,pc)end
 local layout=StaticFindObject('/Script/UMG.Default__WidgetLayoutLibrary');local dpi=layout:GetViewportScale(pc);local size=layout:GetViewportSize(pc)
 local w,h=size.X/dpi,size.Y/dpi
 M.widget:SetDesiredSizeInViewport({X=w,Y=h});M.widget:SetPositionInViewport({X=0,Y=0},false)
 M.panelSlot:SetPosition({X=w/2-350,Y=h-136});M.labelSlot:SetPosition({X=w/2-330,Y=h-104});M.buttonSlot:SetPosition({X=w/2+72,Y=h-111})
 local left,top,right,bottom=math.huge,math.huge,-math.huge,-math.huge;local visible=true
 for _,x in ipairs({M.lo.X,M.hi.X})do for _,y in ipairs({M.lo.Y,M.hi.Y})do for _,z in ipairs({M.lo.Z,M.hi.Z})do
  local screen={};if pc:ProjectWorldLocationToScreen({X=x,Y=y,Z=z},screen,false)then
   left=math.min(left,screen.X/dpi);right=math.max(right,screen.X/dpi);top=math.min(top,screen.Y/dpi);bottom=math.max(bottom,screen.Y/dpi)
  else visible=false end
 end end end
 local rects={{left,top,right-left,2},{left,bottom,right-left,2},{left,top,2,bottom-top},{right,top,2,bottom-top}}
 for i,line in ipairs(M.lines)do
  line.obj:SetVisibility(visible and 3 or 2)
  if visible then local r=rects[i];line.slot:SetPosition({X=r[1],Y=r[2]});line.slot:SetSize({X=math.max(2,r[3]),Y=math.max(2,r[4])})end
 end
end
function M.click()
 if G.valid(M.button)and M.button:IsHovered()and M.onRemove then M.onRemove();return true end
end
return M
