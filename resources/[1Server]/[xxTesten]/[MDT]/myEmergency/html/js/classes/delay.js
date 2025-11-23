class FileSearch{
  constructor(){
    this.timeout = null
  }

  startTimer(value, element){
    if(this.timeout != null){
      clearTimeout(this.timeout);  
    }
    this.timeout = setTimeout(function(){ 
      SearchFiles(element)
    },value);  
  }
}