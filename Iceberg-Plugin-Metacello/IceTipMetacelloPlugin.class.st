"
I'm a plugin to add Metacello extensions into IceTip UI.
"
Class {
	#name : 'IceTipMetacelloPlugin',
	#superclass : 'IcePlugin',
	#category : 'Iceberg-Plugin-Metacello-Plugin',
	#package : 'Iceberg-Plugin-Metacello',
	#tag : 'Plugin'
}

{ #category : 'testing' }
IceTipMetacelloPlugin class >> isAvailableFor: aRepository [
	^ true
]
