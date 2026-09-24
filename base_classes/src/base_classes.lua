local Event             = require('base_classes.Event')
local Form              = require('base_classes.Form')
local DetachedInventory = require('base_classes.DetachedInventory')
local ObjectState       = require('base_classes.ObjectState')
local HUD               = require('base_classes.HUD')
local Meta              = require('base_classes.Meta')


--- @class Voxrame.base_classes
base_classes = {
	--- @type base_classes.Event
	Event             = Event,
	--- @type base_classes.Form
	Form              = Form,
	--- @type base_classes.DetachedInventory
	DetachedInventory = DetachedInventory,
	--- @type base_classes.ObjectState
	ObjectState       = ObjectState,
	--- @type base_classes.HUD
	HUD               = HUD,
	--- @type base_classes.Meta
	Meta              = Meta,
}


return base_classes
