import 'dart:ffi';
 
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
 
void main() {
  runApp(const MyApp());
}
 
class MyApp extends StatelessWidget {
  const MyApp({super.key});
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galeria e Localização',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: Color.teal, useMaterial3: true),
      home: const TelaInicial(),
    );
  }
}
 
class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});
 
  @override
  State<TelaInicial> createState() => _TelaInicialState();
}
 
class _TelaInicialState extends State<TelaInicial> {
  final ImagePicker _picker = ImagePicker();
 
  List<XFile> _imagens = [];
  Position? _position;
  String? _erroLocalizacao;
  bool _carregandoLocalizacao = false;
 
// --- Galeria ---
 
Future<void> _escolherImagens() async{
  try{
    final selecionadas = await _picker.pickMultiImage();
    if(selecionadas.isNotEmpty){
      setState(() => _imagens = selecionadas);
       {
       }catch (e){
        _mostrarMensagem('Erro ao abrir a galeria: $e');
       }
       
      }
      // ----- Logalização -----
 
      Future<void> _obterLocalizacao()async{
        setState(() {
_carregandoLocalizacao = true;
_erroLocalizacao = null;          
        });
        //O GPS do aparelho está ligado?
        try{
          final gpsAtivo = await Geolocator.isLocationServiceEnabled();
          if (!gpsAtivo){
            throw 'O GPS está desligado. Ative a localização do aparelho';
          }
          var permissao = await Geolocator.checkPermission();
          if(permissao == LocationPermission.denied){
            permissao = await Geolocator.requestPermission();
            if(permissao == LocationPermission.denied){
              throw 'Permissão negada de localização';
            }
          }
          if(permissao == LocationPermission.deniedForever){
            throw 'Permissão negada permanente' 'Libere nas configurações do aparelho';
          }
          //Pega a posição atual
          final posicao = await Geolocator.getLastKnownPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
            ),
          );
          setState(() => _posicao = posicao);
        } catch (e) {
setState(() => _erroLocalizacao = e.toString());
        } finally {
          setState(() => _carregandoLocalizacao = false);
        }
        }
void _mostrarMensagem(String texto) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}
 
 // --- Interface ---

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Galeria e Localização')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _secaoLocalizacao(),
          const SizedBox(height: 24),
          _secaoGaleria(),
        ],
      ),
    );
  }
  Widget _secaoLocalizacao(){
    return Card(
      child: Padding(padding: const EdgeInsetsGeometry.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Localização', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (_carregandoLocalizacao)
        const Center(
          child: CircularProgressIndicator())
          else if (_erroLocalizacao != null)
          Text(_erroLocalizacao!,
          style: TextStyle(color: Theme.of(context).colorScheme.error))
          else if (_posicao!= null) ... [
            Text('Latitude: ${_posicao!.latitude.toStringasFixed(6)}'),
            Text('Longiude: ${_posicao!.longitude.toStringasFixed(6)}'),
            Text('Precisão: ${_posicao!.accuracy.toStringasFixed(6)}'),
          ]
          else 
          const Text ('Nenhuma Localização obtida ainda'),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: _carregandoLocalizacao? null: _obterLocalizacao,
          label: const Text('Obter a Localização')),

        ],),),
    );
  }

  Widget _secaoGaleria(){
    return Card(
      child: Padding( padding: const EdgeInsetsGeometry.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Galeria',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _escolherImagens,
        icon: const Icon(Icons.photo_library),
        label: const Text('Escolha a imagem'),),
        const SizedBox(height: 12),
        if(_imagens.isEmpty)
        const Text('Nenhua imagem selecionada')
        else
        GridView.builder(shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),) ///As imagens não vão rolar
        itemCount: _imagens.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossaxisSpacing: 8,
          MainAxisSpacing: 8,),
          itemBuilder:(context,index){
            return ClipRect(
              borderRadius: BorderRadius.circular(8),
              child: 
            )
          }
      ],),),
    );
  }
      }
    }
  }
 
 