module SanguineContractTypeError

public class SanguineTypeErrorFixture {
  public func Value() -> Int32 {
    return "not-an-integer";
  }
}
