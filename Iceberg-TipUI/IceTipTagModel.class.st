"
I am the model of a tag in the repository browser, with its commits and the actions to delete it or check it out.
"
Class {
	#name : 'IceTipTagModel',
	#superclass : 'IceTipCommitishModel',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'comparing' }
IceTipTagModel class >> isTagName: aTagName newerThan: anotherTagName [
	"Compare version tags numerically, so that v12 is newer than v9. Tags with the 'v' prefix come before unprefixed versions, and tags that are not versions come last, in descending alphabetical order."

	| parts otherParts prefixed otherPrefixed |
	parts := self versionPartsOf: aTagName.
	otherParts := self versionPartsOf: anotherTagName.
	(parts isEmpty or: [ otherParts isEmpty ]) ifTrue: [
		parts isEmpty = otherParts isEmpty ifFalse: [ ^ otherParts isEmpty ].
		^ aTagName >= anotherTagName ].
	prefixed := aTagName beginsWith: 'v'.
	otherPrefixed := anotherTagName beginsWith: 'v'.
	prefixed = otherPrefixed ifFalse: [ ^ prefixed ].
	1 to: (parts size min: otherParts size) do: [ :i |
		(parts at: i) = (otherParts at: i) ifFalse: [ ^ (parts at: i) > (otherParts at: i) ] ].
	parts size = otherParts size ifFalse: [ ^ parts size > otherParts size ].
	^ aTagName >= anotherTagName
]

{ #category : 'comparing' }
IceTipTagModel class >> versionPartsOf: aTagName [
	"Answer the numeric parts of a version tag such as v1.12.3 or 2.0.1-rc1 (#(1 12 3), #(2 0 1)), or an empty array when the tag is not a version."

	('v?[0-9]' asRegex matchesPrefix: aTagName) ifFalse: [ ^ #(  ) ].
	^ (((aTagName withoutPrefix: 'v') copyUpTo: $-) splitOn: '.') collect: [ :each | NumberParser parse: each onError: [ 0 ] ]
]

{ #category : 'accessing' }
IceTipTagModel >> commitModels [

	| commits |
	commits := OrderedCollection new.
	self entity commitsDo: [ :each |
		commits add:
			(IceTipCommitModel repositoryModel: self repositoryModel on: each) ].
	^ commits
]

{ #category : 'actions' }
IceTipTagModel >> delete [
	
	IceTipStandardAction new
		repository: self repositoryModel entity;
		message: ('Removing tag {1}' format: { self name });
		onSuccessRepositoryModified;
		do: [ self repositoryModel entity removeTag: self entity ]
]

{ #category : 'accessing' }
IceTipTagModel >> description [
	
	^ self entity name
]

{ #category : 'comparing' }
IceTipTagModel >> isNewerThan: anotherTagModel [

	^ self class isTagName: self name newerThan: anotherTagModel name
]

{ #category : 'actions' }
IceTipTagModel >> newDeleteAction [

	<noCache>
	^ IceTipStandardAction new
		  repository: self repositoryModel entity;
		  message: ('Removing tag {1}' format: { self name });
		  onSuccessRepositoryModified;
		  action: [ self entity delete ];
		  yourself
]

{ #category : 'actions' }
IceTipTagModel >> previewCheckout [
	"this will open a 'checkout browser' that will allow user to validate the changes before 
	 actually checking out (checkout operation will be called in my sibling method, #checkout)"

	(IceTipCheckoutPreviewBrowser onBranch: self) open
]
