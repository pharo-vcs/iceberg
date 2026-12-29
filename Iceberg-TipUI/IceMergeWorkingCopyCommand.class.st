"
I'm a command to perform a merge  of current image sources with head commit.
"
Class {
	#name : 'IceMergeWorkingCopyCommand',
	#superclass : 'IceRepositoryCommand',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'execution' }
IceMergeWorkingCopyCommand >> execute [

	| commit |
	commit := self repository headCommit.
	IceTipStandardAction new
		repository: self repository;
		message: 'Merging ' , commit shortId , ' into the image';
		onSuccessRepositoryModified;
		action: [
			commit merge.
			self repository workingCopy referenceCommit = commit ifFalse: [
				IceMergeAborted signal: 'There is nothing to merge, because the branch is behind the commit of the image. Create a new branch to commit your changes.' ] ];
		onSuccess: [ self beSuccess ];
		executeWithContext: context
]
