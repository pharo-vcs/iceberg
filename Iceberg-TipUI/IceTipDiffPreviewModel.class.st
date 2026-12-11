"
I am the root of the models of the previews that show a diff before an operation, such as a checkout or a merge. My subclasses compute the diff and run the operation.

## Variables

### Instance variables

- **commitish** (`IceCommitish`): the version the operation goes to.
- **diffModel** (`IceTipCommitDiffModel`): the diff shown in the preview.
"
Class {
	#name : 'IceTipDiffPreviewModel',
	#superclass : 'IceTipModel',
	#instVars : [
		'commitish',
		'diffModel'
	],
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'accessing' }
IceTipDiffPreviewModel >> calculateDiff [

	self subclassResponsibility
]

{ #category : 'accessing' }
IceTipDiffPreviewModel >> commitish [
	^ commitish entity
]

{ #category : 'accessing' }
IceTipDiffPreviewModel >> commitish: aCommitish [
	
	commitish := aCommitish
]

{ #category : 'accessing' }
IceTipDiffPreviewModel >> diff [

	^ diffModel ifNil: [
		  | diff |
		  diff := self calculateDiff.
		  diffModel := IceTipCommitDiffModel
			               repositoryModel: self repositoryModel
			               on: diff ]
]

{ #category : 'accessing' }
IceTipDiffPreviewModel >> repository [
	
	^ commitish repositoryModel entity
]

{ #category : 'accessing' }
IceTipDiffPreviewModel >> repositoryName [
	
	^ self repository name
]

{ #category : 'accessing' }
IceTipDiffPreviewModel >> targetName [
	
	^ commitish name
]
