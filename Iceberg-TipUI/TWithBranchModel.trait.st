"
I give a model the list of the branches of its repository and the branch selected by default.
"
Trait {
	#name : 'TWithBranchModel',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'branches' }
TWithBranchModel >> branchModels [

	^ self branches collect: [ :each |
		  IceTipBranchModel repositoryModel: self repositoryModel on: each ]
]

{ #category : 'branches' }
TWithBranchModel >> branches [
	^ self explicitRequirement
]

{ #category : 'accessing' }
TWithBranchModel >> defaultBranchSelection [
	^ self branchModels
		detect: #isHead
		ifNone: [ self hasBranches
				ifTrue: [ self branchModels ifNotEmpty: #anyOne ] ]
]

{ #category : 'testing' }
TWithBranchModel >> hasBranches [ 
	^ self branches isNotEmpty
]
