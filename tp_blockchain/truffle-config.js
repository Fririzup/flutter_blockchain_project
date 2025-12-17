module.exports = {
  networks: {
    development: {
      host: "127.0.0.1",   // Ganache GUI
      port: 7545,          // Port Ganache
      network_id: "*"
    }
  },

  mocha: {
    // timeout: 100000
  },

  compilers: {
    solc: {
      version: "0.5.9"
    }
  }
};
