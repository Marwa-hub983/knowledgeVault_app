class ResponseResult<T> {
  final T? data;
  final String? error;
    final int? errorCode;


  ResponseResult({this.data, this.error,this.errorCode});

  bool get isSuccess => data != null;
  factory ResponseResult.success(T data){
    return ResponseResult(data: data);
  }
  factory ResponseResult.failure({String? message,int? code}){
    return ResponseResult(error: message,errorCode: code);
  }
}
