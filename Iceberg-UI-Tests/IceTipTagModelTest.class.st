Class {
	#name : 'IceTipTagModelTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-UI-Tests-Model',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Model'
}

{ #category : 'running' }
IceTipTagModelTest >> newFixture [

	^ IceSinglePackageFixture inMemory
]

{ #category : 'tests' }
IceTipTagModelTest >> testIsTagNameNewerThanComparesVersionTagsNumerically [

	self assert: (IceTipTagModel isTagName: 'v11' newerThan: 'v9').
	self deny: (IceTipTagModel isTagName: 'v9' newerThan: 'v11').
	self assert: (IceTipTagModel isTagName: 'v1.10.0' newerThan: 'v1.9.0').
	self assert: (IceTipTagModel isTagName: 'v2.0.0' newerThan: '10.0.0').
	self assert: (IceTipTagModel isTagName: 'v1.0.0' newerThan: 'release-alpha').
	self assert: (IceTipTagModel isTagName: 'zeta' newerThan: 'alpha')
]

{ #category : 'tests' }
IceTipTagModelTest >> testRepositoryModelTagModelsAreSortedNewestFirstNumerically [

	| repoModel tagNames |
	#( 'v1' 'v2' 'v9' 'v10' 'v11' 'v1.9.0' 'v1.10.0' 'alpha' ) do: [ :each |
		self repository createTag: each ].
	repoModel := IceTipRepositoryModel on: self repository.

	tagNames := (repoModel tagModels collect: #name) asArray.
	self
		assert: tagNames
		equals: #( 'v11' 'v10' 'v9' 'v2' 'v1.10.0' 'v1.9.0' 'v1' 'alpha' )
]
