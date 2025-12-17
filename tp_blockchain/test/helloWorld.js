const HelloWorld = artifacts.require("HelloWorld");

contract("HelloWorld", accounts => {

  it("Should return the default name", async () => {
    const instance = await HelloWorld.deployed();
    const name = await instance.yourName();
    console.log("Default name:", name);
  });

  it("Should set and get the name correctly", async () => {
    const instance = await HelloWorld.deployed();
    await instance.setName("Rihab", { from: accounts[0] });
    const updatedName = await instance.yourName();
    console.log("Updated name:", updatedName);
    assert.equal(updatedName, "Rihab", "The name should be updated to Rihab");
  });

});
