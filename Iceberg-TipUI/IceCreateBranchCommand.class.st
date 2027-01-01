"
I'm a command to create a new branch from a commit. 
this is usefull in the case of committing changes in unsync repositories (so you open a branch and you commit there)
"
Class {
	#name : 'IceCreateBranchCommand',
	#superclass : 'IceRepositoryCommand',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'execution' }
IceCreateBranchCommand >> execute [
	"The new branch starts from the commit of the image. With the head commit, the image would stay out of sync."

	| branchName |
	branchName := context application newRequest
		              title: 'Create new branch';
		              label: 'Please provide the name of the new branch to be created';
		              openModalWithParent: context window.
	branchName isEmptyOrNil ifTrue: [ ^ self ].
	IceTipStandardAction new
		repository: self repository;
		message: 'Creating branch ' , branchName;
		onSuccessRepositoryModified;
		action: [ self repository createBranch: branchName inCommit: self repository workingCopy referenceCommit ];
		onSuccess: [ self beSuccess ];
		executeWithContext: context
]
