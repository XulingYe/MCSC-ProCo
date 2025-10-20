// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.4.22 <0.9.0;

contract SCProcessFlowSupplyCase{

    //address public operator;
    enum TaskName { StartEvent, 
    Place_order, Receive_order, Make_production_plan, Manufacture_PC_components,
    Store_PC_components, Prepare_PC_components_delivery,
    Submit_samples_for_quality_inspection,  Inspect_and_control_the_quality, 
    Issue_quality_certificate, Require_quality_improvement, EndEvent}

    //ProcessFlow currentProcessFlow;

    struct ProcessUnit{//Currently, all the process units share the same BPMN
        string puid;
        TaskInfo[] currentTasks;
        //bytes bpmn_id; //control the id of the bpmn diagram. Different BU could have different bpmn_id
        //ProcessFlow nextStatus;
        }
    enum TaskStatus {Unstarted, WaitForCondition, Ongoing,  Completed}
    
    struct TaskInfo{
        TaskName taskName;
        string taskNameStr;
        TaskStatus taskStatus; 
    }
    /*struct BUData{//Save the data stored in the blockchain
        string buid;
        string dataName;
        string dataValue;
    }*/
    ProcessUnit[] public allPUsInfo;//Store all names and statuses
    //BUData[] public allBUsData; 

    string[] allPUNames;
    /*constructor()
    {
      operator = msg.sender;
    }*/

    function addMultiPUs(string[] memory puNames)
    public
    {
        for(uint i=0; i<puNames.length;i++)
        {
            addOnePU(puNames[i]);
        }
    }

    function addOnePU(string memory puName)
    public
    {
        ProcessUnit storage pu = allPUsInfo.push();
        pu.puid = puName;
        pu.currentTasks.push(
            TaskInfo(
            {
                taskName: TaskName.StartEvent,
                taskNameStr: "StartEvent",
                taskStatus: TaskStatus.Ongoing
            }
        )
        );
        allPUNames.push(puName);
    }

    function getAllPUNames()
        public
        view
        returns(string[] memory)
    {
        return allPUNames;
    }

    /*function getAllBUData()
        public
        view
        returns(BUData[] memory)
    {
        return allBUsData;
    }*/

    function getAllPUInfo()
        public
        view
        returns(ProcessUnit[] memory)
    {
        return allPUsInfo;
    }

modifier inProcessFlow(string memory puid, TaskName _taskName, TaskStatus _taskStatus){
        for(uint i=0; i<allPUsInfo.length; i++)
        {
           if(keccak256(bytes(allPUsInfo[i].puid)) == keccak256(bytes(puid)))
           {
                bool isCurrentTask = false;
                for(uint j=0; j<allPUsInfo[i].currentTasks.length; j++)
                {
                    if(allPUsInfo[i].currentTasks[j].taskName == _taskName)
                    {
                        isCurrentTask = true;
                        if(allPUsInfo[i].currentTasks[j].taskStatus == _taskStatus)
                        {
                            _;
                            return;
                        }
                        else
                        {
                            //"Invalid task status. Require ["+ _taskStatus +"], but got ["+allPUsInfo[i].currentTasks[j].taskStatus+"].";
                            revert("Invalid task status. Required task status is different from the given task status.");
                        }
                    }
                }
                if(!isCurrentTask)
                {
                    //"Invalid task name. Required ["+ _taskName +"] cannot be found."
                    revert("Invalid task name. Given task name cannot be found.");
                }
           }
        }
        //"Invalid process unit id ["+puid+"]. PUID does not exist."
        revert("Invalid process unit id. PUID does not exist.");
    }

    function getCurrentTask(string memory puid)
        public
        view
        returns(TaskInfo[] memory)
    {
        for(uint i=0; i<allPUsInfo.length; i++)
        {
           if(compareStrings(allPUsInfo[i].puid,puid))
           {
                return allPUsInfo[i].currentTasks;
           }
        }
        TaskInfo[] memory emptyTaskInfo;
        return emptyTaskInfo;
    }

    /*function getCurrentTasksNameStr(string memory puid)
        public
        view
        returns(string[] memory)
    {
        for(uint i=0; i<allPUsInfo.length; i++)
        {
           if(compareStrings(allPUsInfo[i].puid,puid))
           {
                return getProcessName(uint(allPUsInfo[i].status));
           }
        }
        return "";
    }*/

    /*function getNextProcessName(string memory buid)
        public
        view
        returns(string memory)
    {
        for(uint i=0; i<allBUsInfo.length; i++)
        {
           if(compareStrings(allBUsInfo[i].buid,buid))
           {
                return getProcessName(uint(allBUsInfo[i].nextStatus));
           }
        }
        return "";
    }

    function getNextProcessState(string memory buid)
        public
        view
        returns(uint)
    {
        for(uint i=0; i<allBUsInfo.length; i++)
        {
           if(compareStrings(allBUsInfo[i].buid,buid))
           {
                return uint(allBUsInfo[i].nextStatus);
           }
        }
        return 200;
    }*/

    function changeTaskNameStatus(string memory puid, TaskName currentTask, TaskName nextTaskName, 
    string memory nextTaskNameStr, TaskStatus nextTaskStatus) 
        internal
        returns (bool)
    {
        for(uint i=0; i<allPUsInfo.length; i++)
        {
           if(compareStrings(allPUsInfo[i].puid,puid))
           {
                for(uint j=0; j<allPUsInfo[i].currentTasks.length; j++)
                {
                    if(allPUsInfo[i].currentTasks[j].taskName == currentTask)
                    {
                        allPUsInfo[i].currentTasks[j].taskName = nextTaskName;
                        allPUsInfo[i].currentTasks[j].taskNameStr = nextTaskNameStr;
                        allPUsInfo[i].currentTasks[j].taskStatus = nextTaskStatus;
                        return true;
                    }
                }
           }
        }
        return false;
    }

    //Make current Task as completed, make next start as ongoing
    function changeTaskName(string memory puid, TaskName currentTask, TaskName nextTaskName, string memory nextTaskNameStr) 
        internal
        returns (bool)
    {
        for(uint i=0; i<allPUsInfo.length; i++)
        {
           if(compareStrings(allPUsInfo[i].puid,puid))
           {
                for(uint j=0; j<allPUsInfo[i].currentTasks.length; j++)
                {
                    if(allPUsInfo[i].currentTasks[j].taskName == currentTask)
                    {
                        allPUsInfo[i].currentTasks[j].taskName = nextTaskName;
                        allPUsInfo[i].currentTasks[j].taskNameStr = nextTaskNameStr;
                        return true;
                    }
                }
           }
        }
        return false;
    }

    function addNewCurrentTask(string memory puid, TaskName currentTaskName, string memory currentTaskNameStr) 
        internal
        returns (bool)
    {
        for(uint i=0; i<allPUsInfo.length; i++)
        {
           if(compareStrings(allPUsInfo[i].puid,puid))
           {
                allPUsInfo[i].currentTasks.push(TaskInfo(
                {
                    taskName: currentTaskName,
                    taskNameStr: currentTaskNameStr,
                    taskStatus: TaskStatus.Ongoing
                }
                ));
                return true;
           }
        }
        return false;
    }



    /*function setBUdata(string memory buid, string memory dataName, string memory dataValue)
    internal
    {
        allBUsData.push(BUData(
            {
                buid: buid,
                dataName: dataName,
                dataValue: dataValue
            }
        )
        );
    }*/

    /*function getProcessName(uint number)
    private
    pure
    returns (string memory)
    {
        if(number == uint(ProcessFlow.StartEvent))
        {return "StartEvent";}
        
        
        else if (number == uint(ProcessFlow.EndEvent))
        {return "EndEvent";}
        else
        {
            return "error";
        }
    }*/

    function compareStrings(string memory a, string memory b) private pure returns (bool) {
    return (keccak256(abi.encodePacked((a))) == keccak256(abi.encodePacked((b))));
}

}