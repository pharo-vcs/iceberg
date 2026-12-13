"
I check that `IceTipDiscardAllChangesPreviewBrowser` opens on a repository, including one whose working copy refers to no commit yet (a new repository with packages added but nothing committed).
"
Class {
	#name : 'IceTipDiscardAllChangesPreviewBrowserTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'tests' }
IceTipDiscardAllChangesPreviewBrowserTest >> testLoadCommitShortIdWithoutCommit [

	| browser |
	browser := IceTipDiscardAllChangesPreviewBrowser onRepository: (IceTipRepositoryModel on: IceMemoryRepository new).

	self assert: browser loadCommitShortId equals: 'No code loaded'
]
