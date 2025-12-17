import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart'; // Pour la connexion HTTP
import 'dart:convert';
import 'package:flutter/services.dart'; // Pour lire le JSON du contrat

class ContractLinking extends ChangeNotifier {
  // URLs de Ganache
  final String _rpcUrl = "http://127.0.0.1:7545"; // RPC HTTP
  final String _wsUrl = "ws://127.0.0.1:7545/";  // WebSocket

  // Clé privée du compte Ganache
  final String _privateKey =
      "0xfa2667a437bc04c0b09f3f8103bf901f2f5f28ee12219ded0f609fe080a88b1e";

  // Variables Web3dart
  late Web3Client _client;
  bool isLoading = true;
  late String _abiCode;
  late EthereumAddress _contractAddress;
  late Credentials _credentials;
  late DeployedContract _contract;
  late ContractFunction _yourName;
  late ContractFunction _setName;
  late String deployedName;

  // Constructeur
  ContractLinking() {
    initialSetup();
  }

  // Initialisation
  initialSetup() async {
    _client = Web3Client(_rpcUrl, Client());
    await getAbi();
    await getCredentials();
    await getDeployedContract();
  }

  // Lire l'ABI et l'adresse du contrat
  Future<void> getAbi() async {
    String abiStringFile = await rootBundle.loadString("src/artifacts/HelloWorld.json");
    var jsonAbi = jsonDecode(abiStringFile);

    _abiCode = jsonEncode(jsonAbi["abi"]);
    // Adresse du contrat depuis le JSON
    _contractAddress =
        EthereumAddress.fromHex("0xf869E52e442369601fA5FB8e742b07f643b94BC2");
  }

  // Récupérer les credentials pour signer les transactions
  Future<void> getCredentials() async {
    _credentials = await _client.credentialsFromPrivateKey(_privateKey);
  }

  // Récupérer le contrat et ses fonctions
  Future<void> getDeployedContract() async {
    _contract = DeployedContract(
      ContractAbi.fromJson(_abiCode, "HelloWorld"),
      _contractAddress,
    );

    _yourName = _contract.function("yourName");
    _setName = _contract.function("setName");

    await getName(); // Récupérer le nom actuel
  }

  // Lire le nom actuel du contrat
  Future<void> getName() async {
    var currentName = await _client.call(
      contract: _contract,
      function: _yourName,
      params: [],
    );

    deployedName = currentName[0];
    isLoading = false;
    notifyListeners();
  }

  // Modifier le nom dans le contrat
  Future<void> setName(String nameToSet) async {
    isLoading = true;
    notifyListeners();

    await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: _setName,
        parameters: [nameToSet],
        from: await _credentials.extractAddress(),
        maxGas: 100000,
      ),
      chainId: 1337, // Ganache
    );

    await getName(); // Mettre à jour le nom après modification
  }
}
