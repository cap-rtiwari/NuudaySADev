/*********************************************************************************************************************
* Author    :Srinath Vallab
* Date      :7th May, 2019
* Purpose	:Class has parameters which are useful in avoiding recursion in trigger logic.
**********************************************************************************************************************/
public class CheckRecursiveTrigger {
	public static Set<Id> SetOfCaseIDs = new Set<Id>();
	public static boolean afterUpdateCaseRecursion=false;
}