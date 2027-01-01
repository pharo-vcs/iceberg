"
Command that opens the settings on a repository
"
Class {
	#name : 'IceTipSettingsCommand',
	#superclass : 'IceTipRepositoryCommand',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceTipSettingsCommand class >> defaultDescription [

	^ 'Open settings browser to configure Iceberg'
]

{ #category : 'defaults' }
IceTipSettingsCommand class >> defaultName [

	^ 'Settings'
]

{ #category : 'testing' }
IceTipSettingsCommand >> canBeExecuted [ 
	
	"This command can be executed with our without selection"
	^ true
]

{ #category : 'executing' }
IceTipSettingsCommand >> execute [

	(StSettingsBrowser newApplication: self application)
		selectPath: #( tools SCM );
		open
]

{ #category : 'accessing' }
IceTipSettingsCommand >> iconName [

	^ #configuration
]

{ #category : 'accessing' }
IceTipSettingsCommand >> shortcutKey [

	^ $n meta
]

{ #category : 'testing' }
IceTipSettingsCommand >> shouldBeDisplayedOnRightSideInToolbar [

	^ true
]
