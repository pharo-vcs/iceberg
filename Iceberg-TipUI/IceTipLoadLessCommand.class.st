"
I am the history command that shows fewer commits.
"
Class {
	#name : 'IceTipLoadLessCommand',
	#superclass : 'IceTipRepositoryCommand',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceTipLoadLessCommand class >> defaultName [ 
	^ 'Load Less'
]

{ #category : 'executing' }
IceTipLoadLessCommand >> execute [

	^ self context historyPanel loadLess: 20
]

{ #category : 'accessing' }
IceTipLoadLessCommand >> iconName [ 
	^ #windowMinimize .
]
