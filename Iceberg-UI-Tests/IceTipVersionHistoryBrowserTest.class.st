"
I test the browser of the versions of a method when the method has no version in the repository.

## Variables

### Instance variables

- **presenter** (`IceTipVersionHistoryBrowser`): the browser on a method that was never committed.
"
Class {
	#name : 'IceTipVersionHistoryBrowserTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'running' }
IceTipVersionHistoryBrowserTest >> newFixture [

	^ IceWithRemoteAndLocalCommitFixture inGit
]

{ #category : 'running' }
IceTipVersionHistoryBrowserTest >> setUp [
	"The presenter is not opened on purpose: the UI process could draw its window after the tearDown deleted the repository."

	super setUp.
	presenter := IceTipVersionHistoryBrowser onRepository: self repository method: self class >> #newFixture
]

{ #category : 'tests' }
IceTipVersionHistoryBrowserTest >> testPagesAreEmptyWithoutVersion [
	"A page that answers the browser itself embeds the browser in its own notebook, and opening it never ends."

	self assertEmpty: presenter commitList items.
	self assert: presenter newVersionInfoPresenter class equals: SpNullPresenter.
	self assert: presenter newDiffPresenter class equals: SpNullPresenter
]

{ #category : 'tests' }
IceTipVersionHistoryBrowserTest >> testRegisterToolsOnRegistersTheCommitHistory [

	| registry |
	registry := ToolRegistry new.
	registry unregisterToolWithRole: #commitHistory.

	IceTipVersionHistoryBrowser registerToolsOn: registry.

	self assert: (registry toolNamed: #commitHistory) equals: IceTipVersionHistoryBrowser
]
