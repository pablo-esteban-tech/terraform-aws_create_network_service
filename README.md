# AWS Create Network Service - Terraform Module

## Contents

* [Introduccion](#introduccion)
* [Variables de Entrada](#variables-de-entrada)
* [Valores de Salida](#valores-de-salida)
* [Limitaciones](#limitaciones)
* [Ejemplos de Uso](#ejemplos-de-uso)
* [Modulos Secundarios](#modulos-secundarios)
* [Filosofia de Diseño](#filosofia-de-diseño)
* [Backlog](#backlog)

## Introduccion

Este módulo de Terraform se utiliza para la creación de un servicio de red.

Se entiende por servicio de red una o más máquinas levantadas a partir de un Launch Template, administradas por un Autoscaling group, y opcionalmente añadidas a Target Groups y con Load Balancers gestionando el tráfico de entrada, que pueden ser de acceso público o privado.

Se crean los siguientes recursos:

* **Load Balancers** (opcionalmente) para gestionar la recepción de tráfico hacia las instancias o recursos. Pueden ser de tipo NLB ó ALB.
* **Record DNS** (opcionalmente) para asignar un nombre DNS a los Load Balancers.
* **Target Groups** (opcionalmente) para administrar de manera eficiente los recursos a los que los Load Balancers envían tráfico.
* **Autoscaling Groups** (opcionalmente) para administrar de manera eficiente el escalado de instancias.
* **Launch Templates**, para levantar automáticamente instancias con una configuración concreta.
* **Pares de claves SSH** (opcionalmente) para las instancias levantadas a partir de Launch Templates.

## Variables de Entrada

* [Variables Generales](#variables-generales)
* [Variables para Load Balancers](#variables-para-load-balancers)
* [Variables para Target Groups](#variables-para-target-groups)
* [Variables para Autoscaling Groups](#variables-para-autoscaling-groups)
* [Variables para Launch Templates](#variables-para-launch-templates)
* [Variables para Claves SSH de Launch Templates](#variables-para-claves-ssh-de-launch-templates)

### Variables Generales

* **validate_only**: (opcional) un valor booleano donde se indica si la ejecución de este módulo creará los recursos que se definan en el resto de valores de entrada, o simplemente se validará si la configuración proporcionada en las variables es correcta.

### Variables para Load Balancers

La variable donde se especifica la configuración de Load Balancers es `load_balancing_config`. De momento solamente están soportados Load Balancers de tipo NLB y ALB. Esta variable es un map de objetos donde las claves serán el nombre de los recursos creados, con las siguientes cláusulas:

* **internal**: (opcional) valor booleano donde se indica si el LB será privado (valor true) o público (valor false). Cuando es público, se le asignan direcciones IP públicas y es accesible desde el exterior (si los grupos de seguridad indicados lo permiten).

* **listeners**: (requerida) un map de objetos donde se indican los Listeners a crear en cada LB. Están soportadas la mayoría de clases de acciones y opciones proporcionadas por la API de AWS. Es necesario tener en cuenta que, si bien la sintaxis al declarar Listeners no cambia de un ALB a un NLB, solamente puede declararse un Listener por cada NLB, por cómo funciona este tipo de LB. Las características de cada Listener son las siguientes:
  * **port**: (requerida) el puerto por el que el LB escuchará tráfico. No puede indicarse más de un Listener por cada LB que utilice el mismo puerto.
  * **protocol**: (requerida) el protocolo que utilizará el LB al recibir tráfico por el puerto indicado en `port`. Dependiendo del tipo de LB, los protocolos a indicar son diferentes:
    * Para **ALBs**:
      * `HTTP`
      * `HTTPS`
    * Para **NLBs**:
      * `TCP`
      * `UDP`
      * `TLS`
      * `TCP_UDP`
      * `QUIC`
      * `TCP_QUIC`
  * **tls_options**: se trata de un objeto con configuración requerida cuando el LB utiliza un protocolo seguro. Debe tener valor cuando el protocolo es `HTTPS` ó `TLS`, y no debe tenerlo en el resto de casos. Sus opciones son las siguientes:
    * **certificate**: (requerida) un objeto con dos propiedades, donde se indica si el certificado obtenido es de nueva creación o preexistente. Es necesario dar valor a una de sus opciones, pero no a ambas a la vez:
      * **existing**: (opcional) objeto al que se da valor cuando se quiere utilizar un certificado preexistente para un LB que utiilza un protocolo seguro. Sus opciones son:
        * **arn**: (requerida) el ARN del certificado existente.
      * **new**: (opcional) aún está sin implementar. Por favor no utilizar.
    * **ssl_policy**: (opcional) política SSL para el LB. Tener eln cuenta que el módulo de Terraform no comprueba la validez de la string introducida. Por lo general, se recomienda no dar valor a esta opción, y dejar el valor por defecto: `ELBSecurityPolicy-2016-08`.
    * **alpn_policy**: (opcional) la política ALPN. Solo puede tener valor cuando el protocolo del Listener es `TLS`, y en ese caso, el valor por defecto es `None`. Los valores permitidos son:
      * `HTTP1Only`
      * `HTTP2Only`
      * `HTTP2Optional`
      * `HTTP2Preferred`
      * `None`
  * **routing_http_response**: (opcional) opciones para la configuración del comportamiento del Listener en cuanto a la gestión del protocolo HTTP. Solo puede tener valor cuando se trata de un ALB. Sus opciones son las siguientes:
    * **server_enabled**: (optional) indica si el header Server es incluido en la respuesta del LB. Por defecto vale `true`.
    * **strict_transport_security_header_value**: (optional) indica la configuración que el LB proporciona a los clientes relativo al HTTP Strict Transport Security. Por defecto vale `max-age=31536000; includeSubDomains; preload`. Tener en cuenta que este módulo no comprueba la validez de los valores introducidos.
    * **content_security_policy_header_value**: (optional) indica el contenido del header que gestiona el Content-Security-Policy. No tiene valor por defecto, y el módulo no comprueba la validez de los valores introducidos.
    * **access_control**: (optional) un objeto con opciones relativas al control de acceso:
      * **allow_origin**: (optional) indica el valor para el header Access-Control-Allow-Origin. No tiene valor por defecto, y el formato del valor introducido debe ser el de una URL válida.
      * **allow_methods**: (optional) indica los métodos que se pueden utilizar. Tener en cuenta que es una string con los valores separados por comas, o por comas y espacios (Ej: GET,POST).Los valores permitidos son:
        * `GET`
        * `POST`
        * `HEAD`
        * `DELETE`
        * `CONNECT`
        * `OPTIONS`
        * `TRACE`
        * `PATCH`
      * **allow_headers**: (optional) indica los headers que se pueden utilizar. Tener en cuenta que es una string con los valores separados por comas, o por comas y espacios (Ej: Accept,Accept-Language).Los valores permitidos son:
        * `*`
        * `Accept`
        * `Accept-Language`
        * `Cache-Control`
        * `Content-Language`
        * `Content-Length`
        * `Content-Type`
        * `Expires`
        * `Last-Modified`
        * `Pragma`
      * **allow_credentials**: (optional) valor booleano que indica si se permiten credenciales. El valor por defecto es `false`.
      * **max_age**: (optional) indica la cantidad de segundos máxima permitida entre paquetes de red. Debe ser un número entre 0 y 86400.
  * **rules**: (requerida) un map de objetos donde se indican las reglas que definen el comportamiento del Listener, y cómo gestiona el tráfico de entrada. Las claves de este map serán los nombres de las reglas, y sus propiedades son las siguientes:
    * **is_default**: (opcional) valor booleano donde se indica si la regla indicada es la por defecto para el Listener. Cada Listener debe tener solamente una regla con `is_default = true`, y será la regla que se utilizará cuando las condiciones de las demás (si las hay) no se cumplan.
    * **priority**: (opcional) un número entre 1 y 50000, que no puede repetirse para un mismo Listener, e indica, para las reglas que no son la de por defecto, su orden. Aunque no se requiere indicar prioridad, se recomienda mucho (salvo en el caso de la regla por defecto), especialmente para configuraciones que es probable que cambien con el tiempo, porque si no se indica una prioridad especifica, se asigna la siguiente que esté libre. Pero si se ha creado una regla sin indicar prioridad, y luego se crea una nueva a la que sí se le indica, puede haber conflictos. No debe darse valor en caso de la regla por defecto.
    * **actions**: (requerida) un array de entre 1 y 5000 posiciones por cada Listener, donde se definen las acciones a ser ejecutadas en caso de que se utilice la regla que las contiene. Solo puede haber una acción de cada tipo por cada array, y el orden en que se indican importa, ya que siempre será la primera la que se ejecuta primero. El tipo de acción a realizar viene definido por la opción de las siguientes a la que se de valor, ya que solamente puede darse valor a una de ellas simultáneamente:
      * **forward**: objeto con opciones para las acciones de tipo `forward`. Este método está disponible tanto para ALBs como NLBs. Sus opciones son:
        * **target_groups**: (requerida) un array donde se indican los Target Groups a los que el tráfico recibido por el LB es enviado. Debe indicarse al menos una posición, y las opciones de cada objeto son:
          * **name**: (requerida) el nombre del Target Group al que se envía el tráfico. Deben ser nombres de TGs indicados en la variable `target_group_config` de este módulo.
          * **weight**: (opcional) número entre 0 y 999 donde se indica la prevalencia del Target Group indicado sobre los demás que se hayan escogido. Se recomienda dar valor cuando se indica más de un TG de destino para esta acción.
        * **stickiness**: (opcional) objeto de configuración para el Stickiness. Tiene las siguientes opciones:
          * **enabled**: (opcional) valor booleano donde se habilita o deshabilita esta característica. Su valor por defecto es `false`.
          * **duration**: (opcional) número entre 1 y 604800 que indica la duración del stickiness, en caso de haberlo habilitado. El valor por defecto cuando se habilita es 3600.
      * **fixed_response**: objeto con opciones para las acciones de tipo `fixed-response`. Este método está disponible solamente para ALBs. Sus opciones son:
        * **content_type**: (opcional) el valor que el LB debe indicar al usuario ante solicitudes de clientes en el Header HTTP homónimo. El valor por defecto es `text/plain`.Los valores permitidos son:
          * `text/plain`
          * `text/css`
          * `text/html`
          * `application/javascript`
          * `application/json`
        * **message_body**: (requerida) un objeto donde se proporcionan opciones para introducir el contenido a servir por el LB. Tener en cuenta que, por diseño del ecosistema de AWS, este contenido puede tener una longitud máxima de 1024 caracteres, y el módulo no falla en caso de que el contenido obtenido sea mayor, sino que es truncado. Debe darse valor solamente a una de sus opciones:
          * **local_file**: objeto donde se indican las distintas maneras de obtener el contenido web desde un archivo local a la máquina en que se esté ejecutando Terraform. Sus opciones no deben tener valor más de una simultáneamente:
            * **relative_path**: string con la ruta al archivo, que debe encontrarse en la carpeta donde se esté ejecutando el módulo de Terraform principal. Se asume que este módulo, `aws_create_network_service`, se ejecuta como módulo hijo, desde uno que no solamente ejecute a éste, que se entiende como módulo principal. La ruta indicada en este valor no debe comenzar por `/`.
            * **relative_module_path**: si se da valor a esta opción, el archivo se buscará en la carpeta de este módulo hijo, no el módulo principal desde el que éste es llamado. No se recomienda el uso de esta opción. La ruta indicada en este valor no debe comenzar por `/`.
            * **absolute_path**: si se da valor a esta opción, el archivo puede encontrarse en cualquier lugar del sistema de ficheros. La ruta indicada debe comenzar por `/`.
          * **content**: el contenido a ser servido por el LB es proporcionado directamente en los valores de entrada.
          * **web_content**: el contenido a ser servido por el LB proviene de un sitio web existente y accesible desde la máquina en que se ejecuta Terraform. Las opciones en este caso son las siguientes:
            * **url**: (requerida) una string con la URL a utilizar. Debe tener un formato de URL válida.
            * **https_options**: (opcional) un objeto donde se proporciona configuración relacionada con HTTPS. Solo debe tener valor si la URL indicada en `url` comienz acon `https://`:
              * **ca_cert_pem**: (opcional) el certificado en formato PEM de la CA que ha expedido el del servidor web al que se accede.
              * **client_cert_pem**: (opcional) el certificado en formato PEM que el cliente debe utilizar para autenticarse ante el servidor web.
              * **client_key_pem**: (opcional) la clave asociada al certificado indicado en `client_cert_pem`.
              * **insecure**: (opcional) valor booleano donde se indica si el cliente debe comprobar la validez del certificado proporcionado por el servidor web. Por defecto vale `false`.
            * **request_options**: (opcional) objeto con opciones relacionadas con la solicitud enviada al servidor web. 
              * **method**: (opcional) el método HTTP a utilizar. Por defecto vale `GET` y los valores por defecto son:
                * `GET`
                * `POST`
                * `HEAD`
              * **timeout_ms**: (opcional) valor en segundos que se espera hasta recibir la respuesta del servidor, y cuando pasa sin haberla recibido, se falla. Por defecto vale 300.
              * **body**: (opcional) contenido del body de la consulta.
            * **status_codes_accepted**: (opcional) un array con los códigos HTTP que, al ser recibidos, se consideran que la consulta ha tenido éxito. Por defecto vale `[200,201]`, y cada valor debe tener 3 dígitos y comenzar por 2.
      * **redirect**: objeto con opciones para las acciones de tipo `redirect`. Este método está disponible solamente para ALBs. Sus opciones son:
        * **status_code**: (opcional) el código de recirección HTTP a enviar a los clientes. El valor por defecto es `HTTP_301`. Puede tener los siguientes valores:
          * `HTTP_301`
          * `HTTP_302`
        * **host**: (opcional) el nombre del host al que la consulta es redirigida. Puede o bien ser un nombre DNS, o la cláusula reservada `#{host}`, indicando que la consulta se debe reenviar al mismo host que el cliente ha consultado. EL valor por defecto es `#{host}`.
        * **path**: (opcional) el path que debe apendizarse al nombre del host en la consulta redirigida. Puede o bien ser una string de path válida, o la cláusula reservada `#{path}`, indicando que la consulta nueva debe utilizar el mismo path de nuevo. El valor por defecto es `#{path}`.
        * **port**: (opcional) el puerto que debe utilizarse en la consulta redirigida. Puede o bien ser un número de puerto válido, o la cláusula reservada `#{port}`, indicando que la consulta nueva debe utilizar el mismo puerto de nuevo. El valor por defecto es `#{port}`.
        * **protocol**: (opcional) el protocolo que debe utilizarse en la consulta redirigida. Puede o bien ser `HTTP`, `HTTPS`, o la cláusula reservada `#{protocol}`, indicando que la consulta nueva debe utilizar el mismo protocolo de nuevo. El valor por defecto es `#{protocol}`.
        * **query**: (opcional) la query string que debe utilizarse en la consulta redirigida. Puede o bien ser una query string válida, o la cláusula reservada `#{query}`, indicando que la consulta nueva debe utilizar la misma string de nuevo. El valor por defecto es `#{query}`.
      * **authenticate_oidc**: objeto con opciones para las acciones de tipo `authenticate-oidc`. Este método está disponible solamente para ALBs. Sus opciones son:
        * **authorization_endpoint**: (requerida) la URL del endpoint de autorización. Debe ser una URL válida, comenzando por `https://`.
        * **issuer**: (requerida) la URL del issuer. Debe ser una URL válida, comenzando por `https://`.
        * **client_id**: (requerida) string con el ID del cliente.
        * **client_secret**: (requerida) string con el secreto del cliente.
        * **token_endpoint**: (requerida) la URL del endpoint que expede tokens. Debe ser una URL válida, comenzando por `https://`.
        * **user_info_endpoint**: (requerida) la URL del endpoint con información para el usuario. Debe ser una URL válida, comenzando por `https://`.
        * **on_unauthenticated_request**: (opcional) string con la acción a realizar cuando la solicitud no es autenticada correctamente. El valor por defecto es `deny` y los valores son:
          * `deny`
          * `allow`
          * `authenticate`
        * **scope**: (opcional) string con los dinstintos scopes separados por espacios.
        * **session_cookie_name**: (opcional) nombre de la cookie donde se referencia a la sesión autenticada.
        * **session_timeout**: (opcional) número de segundos de duración de la sesión autenticada.
        * **extra_params**: (opcional) parámetros adicionales de configuración OIDC, dispuestos en un map de strings.
      * **jwt_validation**: objeto con opciones para las acciones de tipo `jwt-validation`. Este método está disponible solamente para ALBs. Sus opciones son:
        * **issuer**: (requerida) la URL del issuer. Debe ser una URL válida, comenzando por `https://`.
        * **jwks_endpoint**: (requerida) la URL del endpoint JWKS. Debe ser una URL válida, comenzando por `https://`.
        * **claims**: (opcional) array de objetos donde en cada uno se indica una claim distinta. Las opciones de los objetos son:
          * **name**: (requerida) nombre del claim, que NO puede tener los siguientes valores:
            * `iss`
            * `exp`
            * `nbf`
            * `iat`
          * **values**: (requerida) un array de strings con los valores permitidos para el claim especificado en `name`. Este array debe tener al menos una posición, y las posiciones no deben tener espacios.
    * **conditions**: (opcional) objeto con las condiciones que se deben cumplir para que las acciones de la regla en la que aparecen sean ejecutadas. No deben indicarse condiciones en la regla por defecto, y por tanto los NLBs que no pueden tener más de una regla por Listener, no son compatibles con las condiciones. En este objeto pueden indicarse todos los tipos de condición que se deseen, y cada uno de los siguientes objetos representa cada tipo:
      * **host_header**: si se da valor a este objeto, se realiza filtrado en base al header Host. Solamente una de sus propiedades puede tener valor simultáneamente. Las opciones son las siguientes:
        * **regex**: (opcional) un array de strings con expresiones regulares.
        * **values**: (opcional) un array de strings con valores fijos.
      * **http_header**: si se da valor a este array de objetos, se realiza filtrado en base a headers definidos por el usuario. Cada posición del objeto hace referencia a un header por el que se realiza filtrado. Las opciones de cada objeto son las siguientes:
        * **name**: (requerida) el nombre del header.
        * **regex**: (opcional) un array de strings con expresiones regulares. No puede tener valor al mismo tiempo que `values`.
        * **values**: (opcional) un array de strings con valores fijos.
      * **path_pattern**: si se da valor a este objeto, se realiza filtrado en base al path. Solamente una de sus propiedades puede tener valor simultáneamente. Las opciones son las siguientes:
        * **regex**: (opcional) un array de strings con expresiones regulares.
        * **values**: (opcional) un array de strings con valores fijos.
      * **query_string**: si se da valor a este array de objetos, se realiza filtrado en base a la query string. Cada posición del array tiene las siguientes propiedades:
        * **key**: (requerida) nombre de la clave.
        * **value**: (requerida) valor de la clave seleccionada.
      * **source_ip**: si se da valor a este array de strings, se realiza filtrado en base a la IP de los clientes. Cada posición es un bloque CIDR (Ej: `10.10.10.0/24`). Si se da valor al array, debe tener al menos una posición.
    * **transform**: (opcional) objeto con las transformaciones que se realizan cuando las condiciones de la regla se cumplen. No deben indicarse transformaciones en la regla por defecto, y por tanto los NLBs que no pueden tener más de una regla por Listener, no son compatibles con las transformaciones. En este objeto pueden indicarse todos los tipos de transformación que se deseen, y cada uno de los siguientes objetos representa un tipo:
      * **host_header_rewrite**: si se da valor a este objeto, se efectúa un remplazo del header Host. Tiene las siguientes opciones:
        * **regex**: (requerida) string de 1024 caracteres como máximo, con expresiones regulares que debe cumplir el header Host original para ser remplazado.
        * **replace**: (requerida) string de 1024 caracteres como máximo, con los valores de remplazo.
      * **url_rewrite**: si se da valor a este objeto, se efectúa un remplazo de la URL. Tiene las siguientes opciones:
        * **regex**: (requerida) string de 1024 caracteres como máximo, con expresiones regulares que debe cumplir la URL original para ser remplazada.
        * **replace**: (requerida) string de 1024 caracteres como máximo, con los valores de remplazo.
  * **tcp_idle_timeout_seconds**: (opcional) número de segundos de duración para sesiones TCP mantenidas con Keep Alive. Solo debe tener valor para NLBs con `protocol = TCP`.
  * **tags**: (opcional) map de strings con tags para el Listener.
* **security_config**: (requerida) objeto con opciones relacionadas con la seguridad de los Load Balancers.
  * **desync_mitigation_mode**: (opcional) indica el comportamiento del LB ante solicitudes que presentan un riesgo referente al HTTP desync. El valor por defecto es `defensive` y los vlaores son:
    * `defensive`
    * `strictest`
  * **security_groups**: (requerida) un map de objetos donde se indican los nombres y propiedades de los Security Groups asociados al LB. Este parámetro está pensado para que sea sencillo introducir los valores de salida del módulo `aws_create_security_group`, pero si se respeta la estructura, es posible introducir la información manualmente. Las claves representan a cada SG, y cada objeto tiene las siguientes características:
    * **id**: (requerida) el ID del SG.
* **network_config**: (requerida) objeto con configuración relativa al networking para el LB:
  * **subnets**: (requerida) un map de objetos, donde cada objeto representa una subred en que se despliega el LB, y se espera el objeto devuelto por un recurso de tipo `aws_subnet`. El módulo no comprueba el tipo de subred enlazada, y cada una de las subredes indicadas deben estar en una AZ diferente. En el caso de NLBs, si bien es posible cambiar la cantidad de subredes a las que están enlazados en caliente, al reducirla se fuerza la recreación del recurso. Para ALBs, se deben indicar al menos 2 subredes. Los objetos de cada subred tienen las siguientes características:
    * **id**: (requerida) el ID de la subred. Debe ser único por cada LB.
    * **availability_zone**: (requerida) el ID de la AZ de la subred. Debe ser único por cada LB.
    * **vpc_id**: (requerida) el ID de la VPC a la que pertenece la subred. Debe ser el mismo para todas las subredes de un LB.
    * **private_ipv4_address**: (opcional) la dirección IP que recibe el LB en la subred. Esta opción solo puede tener valor para NLBs.
  * **client_keep_alive**: (opcional) número en segundos en que las sesiones con clientes son mantenidas por Keep Alive. Debe ser un número entre 60 y 604800. EL valor por defecto es 600.
* **application_lb_config**: (opcional) objeto con opciones exclusivas para ALBs. El hecho de dar valor a este objeto convierte al LB en un ALB, y no debe tener valor al mismo tiempo que `network_lb_config`. Las opciones son:
  * **idle_timeout**: (opcional) número de segundos entre 1 y 3600 en que las sesiones pueden mantenerse vivas sin paquetes de red, por defecto 60.
  * **http_config**: (opcional) objeto con opciones que definen el comportamiento del LB en cuanto al protocolo HTTP.
    * **enable_http2**: (opcional) valor booleano donde se indica si se habilita HTTP2. Por defecto vale `true`.
    * **preserve_host_header**: (opcional) valor booleano donde se indica si se mantiene el valor del header Host. Por defecto vale `false`.
    * **drop_invalid_header_fields**: (opcional) valor booleano donde se indica si se elimina el valor de aquellos headers cuyos nombres o valores no sean correctos. Por defecto vale `true`.
    * **enable_tls_version_and_cipher_suite_headers**: (opcional) valor booleano donde se habilitan algunos headers relacionados con el handshaking TLS. Por defecto vale `false`.
    * **enable_xff_client_port**: (opcional) valor booleano donde se indica si se mantiene el puerto en el header X-Forwarded-For. Por defecto vale `false`.
    * **xff_header_processing_mode**: (opcional) valor booleano donde se indica el comportamiento respecto al header X-Forwarded-For. Por defecto vale `append` y los valores permitidos son:
      * `append`
      * `preserve`
      * `remove`
* **network_lb_config**: (opcional) objeto con opciones exclusivas para NLBs. El hecho de dar valor a este objeto convierte al LB en un NLB, y no debe tener valor al mismo tiempo que `application_lb_config`. Las opciones son:
  * **enable_cross_zone_load_balancing**: (opcional) permite que cualquier nodo del NLB pueda distribuir tráfico entre endpoints de cualquier AZ en las que esté desplegado. Por defecto vale `false`.
  * **dns_record_client_routing_policy**: (opcional) controla el comportamiento del NLB en cuanto a la posibilidad de enviar tráfico a nodos en distintas AZs. Por defecto vale `any_availability_zone` y los posibles valores son:
    * `any_availability_zone`
    * `availability_zone_affinity`
    * `partial_availability_zone_affinity`
  * **enforce_security_group_inbound_rules_on_private_link_traffic**: (opcinal) indica si las reglas de entrada de grupos de seguridad enlazados a este LB deben ser utilizadas de manera unilateral en caso de que el tráfico provenga a través de PrivateLink. Por defecto vale `on`, los valores permitidos son:
    * `on`
    * `off`
  * **secondary_ips_auto_assigned_per_subnet**: (opcional) indica la cantidad de IPs secundarias a asignar al NLB en cada subred donde tiene presencia. Debe ser un número de 0 a 7, por defecto 0.
* **logging_config**: (opcional) un objeto donde se configura si se quieren almacenar los diferentes tipos de logs emitidos por el LB, y el bucket S3 donde hacerlo. Cada uno de los sigueintes objetos define un tipo de logs que genera el LB, y se puede dar valor a todos, ninguno, o algunos de ellos.
  * **access_logs**: (opcional) objeto con las opciones para configurar una ubicación donde almacenar los logs de acceso, es decir, de los clientes que lo utilizan.
    * **enabled**: (opcional) valor booleano donde se activa el almacenamiento de este tipo de logs. Por defecto vale `false`.
    * **bucket**: (opcional) ID del Bucket S3 donde se almacenan los logs. Debe permitir que este LB proyecte sus logs en él. Si `enabled = true`, esta propiedad debe tener valor.
    * **prefix**: (opcional) ruta desde la raíz del Bucket S3 donde los logs son almacenados. Por defecto se almacenan en la raíz del mismo.
  * **connection_logs**: (opcional) objeto con las opciones para configurar una ubicación donde almacenar los logs de las conexiones efectuadas con el LB.
    * **enabled**: (opcional) valor booleano donde se activa el almacenamiento de este tipo de logs. Por defecto vale `false`.
    * **bucket**: (opcional) ID del Bucket S3 donde se almacenan los logs. Debe permitir que este LB proyecte sus logs en él. Si `enabled = true`, esta propiedad debe tener valor.
    * **prefix**: (opcional) ruta desde la raíz del Bucket S3 donde los logs son almacenados. Por defecto se almacenan en la raíz del mismo.
  * **health_check_logs**: (opcional) objeto con las opciones para configurar una ubicación donde almacenar los logs de los health checks que el LB realiza a los potenciales targets a los que envía tráfico. Este tipo de logging solo está disponible para ALBs.
    * **enabled**: (opcional) valor booleano donde se activa el almacenamiento de este tipo de logs. Por defecto vale `false`.
    * **bucket**: (opcional) ID del Bucket S3 donde se almacenan los logs. Debe permitir que este LB proyecte sus logs en él. Si `enabled = true`, esta propiedad debe tener valor.
    * **prefix**: (opcional) ruta desde la raíz del Bucket S3 donde los logs son almacenados. Por defecto se almacenan en la raíz del mismo.
* **dns_record_config**: (opcional) un objeto con configuración para la creación de un record DNS en Route 53 que apunte al LB. Si no se proporciona valor a este objeto, no se crea el record. Tiene las siguientes opciones:
  * **type**: (opcional) el tipo de record a crear. Puede tener los siguientes valores:
    * `alias`: (por defecto) el record a crear es de tipo A y apunta directamente al LB. Es decir, cuando un cliente realiza una consulta DNS al nombre especificado en el record, el valor devuelto es la o las IPs del LB.
    * `CNAME`: se crea un record de tipo CNAME que apunta al nombre DNS canónico del LB dentro del sistema AWS, y éste apunta a las direcciones IP asignadas al LB.
  * **name**: (opcional) el nombre a asignar al LB en la zona DNS indicada. Debe ser o bien solamente la última parte del nombre completo, sin incluir el nombre de la zona (Ej: indicar `my-lb` resulta en el nombre canónico `my-lb.<nombre_zona>`), o bien una de las siguientes cláusulas:
    * `#{lb_name}`: (por defecto) el nombre a asignar al LB es el mismo que se le ha dado para identificarlo en `var.load_balancing_config`.
    * `#{domain_name}`: si se proporciona este valor, se accede al LB cuando la consulta DNS es de tipo A y referencia al nombre de la zona DNS. Solo puede utilizarse esta cláusula cuando `type = alias` y se ha proporcionado la información relativa a la zona a través de `hosted_zone.name`.
  * **hosted_zone**: (requerida) un objeto donde se proporciona la información sobre la zona de Route 53 en la que se crea el record. Existen dos maneras de proporcionar la información de la zona, mutuamente excluyentes:
    * **id**: un string con el ID de la zona de Route 53. 
    * **name**: un string con el nombre DNS de la zona. El módulo utilizará un data source para obtener el ID de la misma.
  * **ttl**: (opcional) un número donde se indica el TTL del record DNS. Solo se le puede dar valor cuando `type = CNAME`, y en ese caso el valor por defecto es 600.
* **minimum_capacity_units**: (opcional) el número mínimo de unidades que deben estar disponibles para que el LB pueda dar servicio.
* **enable_deletion_protection**: (opcional) valor booleano donde se indica si se habilita la protección contra borrado accidental para el LB. Por defecto vale `false`.
* **tags**: (opcional) map de strings donde el usuario puede proporcionar sus propias etiquetas para el recurso.


### Variables para Target Groups

La variable donde se especifica la configuración de Target Groups es `target_group_config`. Actualmente solamente están soportados los TGs de instancias, no los de IPs, Lambda, u otros tipos. Todos los TGs declarados en este map deben estar enlazados a algún Load Balancer, a través de su propiedad `load_balancing_config[*].listeners[*].actions[*].forward`. Esta variable es un map de objetos donde las claves serán el nombre de los recursos creados, con las siguientes cláusulas:

* **target_config**: (requerida) un objeto con opciones de configuración para los targets asociados.
  * **protocol**: (requerida) el nombre del protocolo a utilizar por el Load Balancer para remitir el tráfico recibido a las instancias. No es necesario que sea el mismo que utiliza el LB en sus listeners de entrada. Los valores que pueden introducirse dependen del tipo de LB:
    * `HTTP`: ALB
    * `HTTPS`: ALB
    * `TCP`: NLB
    * `UDP`: NLB
    * `TLS`: NLB
    * `TCP_UDP`: NLB
    * `QUIC`: NLB
    * `TCP_QUIC`: NLB
  * **instance_port**: (requerida) el puerto que el Load Balancer debe usar para reenviar el tráfico de entrada a las instancias. Puede no ser el mismo que utiliza el LB en sus listeners.
  * **deregistration_delay**: (opcional) indica los segundos que un LB espera entre que un target es declarado en estado Draining, y Unused. Se suele utilizar para permitir que el target siga, durante ese período de tiempo, gestionando conexiones con clientes que estaban utilizando dicho target previamente, sin aceptar a clientes nuevos. Por defecto vale 300.
  * **control_port**: (opcional) puerto utilizado por el Target Optimizer Agent (en caso de implementarlo) de las instancias, para tráfico de control entre el LB y los targets. Solo puede tener valor cuando el TG está asociado a un ALB.
  * **health_check**: (opcional) objeto con opciones para la configuración de los testeos periódicos que se realizan para comprobar que los targets están disponibles para recibir y gestionar tráfico de clientes:
    * **enabled**: (opcional) valor booleano con que se activa o desactiva el health check. Por defecto vale `true`.
    * **protocol**: (opcional) el protocolo utilizado para los health checks. Puede tener distintos valores: 
      * `HTTP`: (por defecto) para TGS asociados a ALBs y NLBs.
      * `HTTPS`: para TGS asociados a ALBs y NLBs. 
      * `TCP`: únicamente para TGS asociados a NLBs.
    * **port**: (opcional) una string con el puerto a utilizar para ejecutar health checks. Puede o bien ser un número de puerto, o la cláusula `traffic-port` (valor por defecto), en cuyo caso se utiliza el mismo puerto indicado en `instance_port`.
    * **healthy_threshold**: (opcional) número entre 2 y 10 con la cantidad de health checks que deben resultar exitosos para que un target sea considerado saludable.  Por defecto vale 3.
    * **unhealthy_threshold**: (opcional) número entre 2 y 10 con la cantidad de health checks que deben resultar fallidos para que un target sea considerado saludable. Por defecto vale 3.
    * **interval**: (opcional) número entre 5 y 300, indica los segundos que transcurren entre un health check y el siguiente. Por defecto vale 30.
    * **matcher**: (opcional) string que indica el código retornado por el target ante un health check para considerarlo exitoso. Estos códigos varían entre el uso de protocolos y este módulo no comprueba la validez de los mismos. Cuando el protocolo de los health checks es `HTTP` ó `HTTPS`, el valor por defecto es `200`.
    * **path**: (opcional) el path a incluir en la consulta del health check. Solo puede tener valor cuando el protocolo de los health checks es `HTTP` ó `HTTPS`, y en ese caso el valor por defecto es `/`.
    * **timeout**: (opcional) un número de segundos entre 2 y 120, que indica el tiempo que debe transcurrir tras ser lanzado un health check para ser considerado fallido. Debe ser menor que `interval` y por defecto vale 6.
    * **target_health_state**: (opcional) un objeto con opciones relacionadas al comportamiento del Load Balancer con targets que son marcados como no saludables. Solamente puede tener valor en caso de NLBs cuyo protocolo sea `TCP` o `TLS`.
      * **enable_unhealthy_connection_termination**: (opcional) valor booleano que indica si el LB debe terminar las conexiones de targets que son marcados no saludables. Por defecto vale `true`.
      * **unhealthy_draining_interval**: (opcional) un número entre 0 y 360000 que indica los segundos que se permite que las conexiones establecidas con targets no saludables permanezcan activas. Solo debe tener valor si `enable_unhealthy_connection_termination = false`.
  * **attachment**: (opcional) objeto con opciones sobre los recursos a enlazar al Target Group. De momento solamente pueden  indicarse Autoscaling Groups indicados a través de `auto_scaling_config` o instancias EC2 creadas por métodos externos. Las opciones de este objeto no son mutuamente excluyentes, puede darse valor a todas, a ninguna, o algunas.
    * **instances**: (opcional) map de objetos, donde cada uno representa una instancia a ser enlazada al Target Group. Las propiedades de cada objeto son:
      * **id**: (requerida) el ID de la instancia.
      * **port**: (opcional) string donde se indica o bien el número de puerto a utilizar para reenviar tráfico a la instancia, o bien la cláusula `target_instance_port` (valor por defecto), para utilizar el mismo puerto que el indicado en `target_config.instance_port`.
    * **autoscaling_groups**: (opcional) array de strings, donde cada posición es el nombre de un Autoscaling Group declarado en `auto_scaling_config`. Este es el método recomendado de gestión de targets.
* **load_balancing_config**: (opcional) objeto con opciones relacionadas con el comportamiento del Target Group cuando está enlazado a un Load Balancer.
  * **load_balancing_algorithm_type**: (opcional) indica el algoritmo a seguir por el Target Group para la distribución de tráfico a sus targets. Solo puede tener valor cuando el TG está asociado a un ALB, y en ese caso el valor por defecto es `round_robin`. Los valores permitidos son:
    * `round_robin`
    * `least_outstanding_requests`
    * `weighted_random`
  * **load_balancing_anomaly_mitigation**: (opcional) cuando esta opción está activada, el Target Group reduce la cantidad de tráfico enviado a targets que exhiben comportamientos anómalos en los health checks. Solo puede tener valor cuando `load_balancing_algorithm_type = weighted_random`, y los valores permitidos son `on` y `off` (por defecto).
  * **slow_start**: (opcional) el tiempo en que un nuevo target acepta una cantidad reducida de nuevas conexiones, para evitar sobrecargarlo cuando el algoritmo de reparto de carga se basa en priorizar aquellos targets que tengan menor carga en cada momento. Debe ser un número que o bien vale 0, o bien entre 30 y 900. Solo puede tener valor si el TG está asociado a un ALB, y solamente si `load_balancing_algorithm_type = round_robin`.
  * **dns_failover**: (opcional) indica parámetros para la configuración de AZs como no saludables en DNS, y que las IPs del LB en dicha AZ no sean devueltas ante consultas DNS. Sus opciones son mutuamente excluyentes, es decir, solo debe indicarse una de ellas.
    * **minimum_healthy_targets_count**: (opcional) la cantidad mínima de targets que deben estar saludables para que la AZ sea considerada saludable. No debe tener valor al mismo tiempo que `minimum_healthy_targets_percentage`.
    * **minimum_healthy_targets_percentage**: (opcional) el porcentaje del total de targets que deben estar saludables para que la AZ sea considerada saludable. No debe tener valor al mismo tiempo que `minimum_healthy_targets_count`.
  * **stickiness**: (opcional) configuración relativa al stickiness de los targets.
    * **enabled**: (opcional) valor booleano con que se activa o desactiva el stickiness. El valor por defecto es `false`.
    * **type**: (opcional) el tipo de stickiness a utilizar. Si está activada, esta opción debe tener un valor de los permitidos, que dependen del tipo de LB al que el TG está enlazado: 
      * `app_cookie`, para TGs enlazados a ALBs.
      * `lb_cookie`, para TGs enlazados a ALBs.
      * `source_ip`, para TGs enlazados a NLBs.
    * **cookie_duration**: (opcional) número entre 1 y 604800 que indica el tiempo en segundos de duración de la cookie usada para el control del stickiness de clientes, en caso de que el Load Balancer sea un ALB, y `type = lb_cookie`. No debe tener valor en el resto de casos.
    * **cookie_name**: (opcional) nombre de la cookie a utilizar para el control del stickiness de clientes, en caso de que el Load Balancer sea un ALB, y `type = app_cookie`. No debe tener valor en el resto de casos.
* **tags**: (opcional) map de strings con etiquetas que añadir al Target Group.

### Variables para Autoscaling Groups

La variable donde se especifica la configuración de Autoscaling Groups es `auto_scaling_config`. De momento algunas características como la Warm Pool, las Capacity Reservations, y Placement Groups, no están soportadas. Esta variable es un map de objetos donde las claves serán el nombre de los recursos creados, con las siguientes cláusulas:

* **capacity**: (requerida) objeto con opciones relacionadas con la capacidad y escala del ASG.
  * **min_size**: (opcional) cantidad mínima de instancias que debe tener el ASG. Por defecto vale 0, y si no se indica ni `desired_units`, ni ninguna política de autoescalado, la cantidad de instancias del ASG al ser creado coincide con este valor.
  * **max_size**: (requerida) la cantidad máxima de instancias que el ASG puede tener.
  * **desired_units**: (opcional) número de instancias deseadas, es decir, que al ejecutar `terraform apply`, el ASG tendrá. Dar valor a esta opción convierte al ASG en un grupo de escalado estático, y no puede dársele valor al mismo tiempo que se declaran políticas de autoescalado.
  * **wait_for_capacity_timeout**: (opcional) tiempo máximo que el ASG mantiene vivas a instancias nuevas hasta que son retiradas, si no han conseguido llegar a un estado saludable. EL valor por defecto es `10m`, y este módulo no comprueba la sintaxis de este parámetro.
  * **elb_capacity**: (opcional) objeto con opciones con que se define el comportamiento de Terraform y la espera a la hora de marcar un Autoscaling Group como desplegado correctamente. No dar valor a este objeto hará que el ASG sea considerado desplegado cuando el propio recurso sea creado, sin esperar a que sus instancias se encuentren saludables.
    * **min_capacity_on_creation**: (opcional) la cantidad mínima de instancias que deben estar saludables durante la creación del ASG para que el recurso sea considerado desplegado. Terraform esperará a que esta cantidad de instancias sean desplegadas.
    * **wait_for_elb_capacity_on_update**: (opcional) cantidad de instancias que deben estar saludables durante una actualización de las propiedades de este Autoscaling Group para que sea considerado desplegado correctamente.
  * **capacity_distribution_strategy**: (opcional) indica el comportamiento a la hora de distribuir las instancias en distintas AZs. Los valores permitidos son:
    * `balanced-best-effort` (por defecto)
    * `balanced-only`
* **scaling**: (opcional) objeto con opciones relacionadas al escalado.
  * **termination_policies**: (opcional) array de strings con los nombres de las políticas a seguir por el ASG a la hora de decidir las instancias que deben ser reemplazadas en eventos de escalado. El valor por defecto es `["Default"]`, y en caso de dársele valor, o bien no se incluye la política `Default`, o en caso de que aparezca, debe ser la última posición del array. Los valores permitidos son:
    * `Default`
    * `OldestInstance`
    * `NewestInstance`
    * `OldestLaunchConfiguration`
    * `ClosestToNextInstanceHour`
    * `OldestLaunchTemplate`
    * `AllocationStrategy`
  * **enable_scale_in_protection**: (opcional) valor booleano que indica si se permite el escalado negativo, es decir, reducir la cantidad de instancias del ASG.
  * **secs_between_scaling_actions**: (opcional) tiempo en segundos que debe transcurrir entre una acción de escalado y la siguiente, es el Default Cooldown. El valor por defecto es 60.
  * **instance_maintenance_policy**: (opcional) objeto donde se define el comportamiento del ASG en cuanto al remplazo de instancias durante actualizaciones de capacidad. No dar valor a este objeto indica que no hay política de mantenimiento.
    * **min_healthy_percentage**: (opcional) porcentaje mínimo de la flota completa de instancias que debe mantenerse en un estado saludable y recibiendo tráfico de entrada. Debe ser un número entre 0 y 100, y por defecto vale 90.
    * **max_healthy_percentage**: (opcional) porcentaje máximo de la flota completa de instancias que puede alcanzarse durante un evento de actualización de capacidad. Debe ser un número entre 100 y 200, y por defecto vale 100.
* **policies**: (opcional) objeto donde se definen las políticas del ASG, tanto de autoescalado, como predictivas. 
  * **auto_scaling_policies**: (opcional) map donde se incluye la configuración de políticas de autoescalado para el ASG. Mientras este objeto no tenga valor, o no se declaren políticas en el map, será la propiedad `capacity.desired_units`, o en última instancia `capacity.min_size` la que dicte la cantidad de réplicas que tiene el ASG. Cada objeto que representa una política tiene las siguientes propiedades, donde se incluyen los tipos de política a utilizar, de los que solamente uno puede tener valor:
    * **enabled**: (opcional) valor booleano con que se habilita o deshabilita cada política individualmente. Por defecto vale `true`.
    * **instance_warmup**: (opcional) número de segundos en que las instancias del ASG no contribuyen a las métricas de CloudWatch que analizan el comportamiento de las mismas, inmediatamente tras haber sido lanzadas. Si no se le da valor, se utiliza el mismo que en `instance_config.default_instance_warmup`.
    * **simple_scaling**: (opcional) si se da valor a esta propiedad, la política será de autoescalado simple. No puede tener valor al mismo tiempo que `step_scaling` o `target_tracking_scaling`.
      * **secs_between_scaling_actions**: (opcional) número que indica los segundos mínimos que deben transcurrir entre una acción de escalado y la siguiente. Por defecto vale 60.
      * **adjustment**: (requerida) objeto con opciones sobre el ajuste de la capacidad del ASG.
        * **type**: (opcional) el tipo de ajuste que se realiza ante acciones de autoescalado. Tiene los siguientes valores:
          * `ChangeInCapacity` (por defecto)
          * `ExactCapacity`
          * `PercentChangeInCapacity`
        * **value**: (requerida) el ajuste numérido que se realiza sobre la capacidad actual del ASG. Dependiendo del valor de `type` este valor tiene una repercusión diferente:
          * `ChangeInCapacity`: se altera la capacidad actual en función de `value`, o bien aumentando la cantidad (si es un número positivo) o bien reduciéndola (si es un número negativo).
          * `ExactCapacity`: la capacidad pasa a ser el valor indicado en `value`.
          * `PercentChangeInCapacity`: similar a `ChangeInCapacity`, solo que los cambios son expresados en porcentajes, por lo que debe ser un nñumero entre -100 y 100.
        * **min_magnitude**: (opcional) solo puede tener valor si `type = PercentChangeInCapacity`, y expresa el cambio mínimo sobre la capcidad que debe manifestarse en el Load Balancer, aunque el valor indicado en `value` no altere la capacidad del ASG lo suficiente para llegar a simbolizar un cambio.
      * **cloudwatch_alarm**: (requerida) el objeto que cuenta con las propiedades relacionadas con la alerta de Cloudwatch que asociar a la política.
        * **name**: (opcional) nombre para la alerta de Cloudwatch a crear. Si no se le da valor, se utiliza la sintaxis `<nombre_asg>_<nombre_politica>_alarm`.
        * **description**: (opcional) descripción de la alarma.
        * **comparison_operator**: (requerida) indica la operación que la alerta realiza para comprobar la relación entre el valor actual de la métrica o consulta de Cloudwatch, y el Threshold. Cuando la relación indicada se cumple, el estado de alarma se activa. Los posibles valores son:
          * `GreaterThanOrEqualToThreshold`
          * `GreaterThanThreshold`
          * `LessThanThreshold`
          * `LessThanOrEqualToThreshold`
          * `LessThanLowerOrGreaterThanUpperThreshold`
          * `LessThanLowerThreshold`
          * `GreaterThanUpperThreshold`
        * **threshold**: (requerida) el valor numérico que indica el punto que es analizado con respecto a la métrica o consulta, para comprobar si actualmente el estado es de alarma.
        * **evaluation_periods**: (opcional) valor numérico que indica la cantidad de veces seguidas que la relación entre la métrica y el threshold coincide con la indicada en `comparison_operator` para que se active el estado de alarma.
        * **actions_linked**: (opcional) un objeto con opciones sobre el enlazado de esta política de autoescalado con otros estados de la métrica de Cloudwatch aparte del de alarma.
          * **insufficient_data**: (opcional) valor booleano que, cuando vale `true`, enlaza a esta política de autoescalado con la alerta de Cloudwatch no solo en el estado de alarma, sino también en el estado `insufficient_data`.
          * **ok**: (opcional) valor booleano que, cuando vale `true`, enlaza a esta política de autoescalado con la alerta de Cloudwatch no solo en el estado de alarma, sino también en el estado `ok`. No se recomienda el uso de esta opción, ya que indicaría que la política estaría permanentemente escalando, tanto en el estado de alarma (al que siempre está enlazada) como en el estado ok. 
        * **custom_metrics**: (requerida) array de objetos donde se indican la métrica o métricas de Cloudwatch que retornan datos a ser analizados y comparados con el Threshold. Todos los objetos de un mismo array comparten contexto y trabajan conjuntamente. Cada objeto tiene las siguientes opciones:
          * **id**: (requerida) una string que identifica a cada métrica en un array `custom_metrics`, y puede ser referenciado por otras métricas de su mismo array para la obtención de datos y un control preciso sobre la obtención de los datos.
          * **label**: (opcional) descripción de la métrica.
          * **return_data**: (opcional) un valor booleano que indica si el valor retornado por este objeto de métrica es el retornado, y por tanto el utilizado para las comparaciones con el Threshold. Solamente un objeto de métrica puede tener esta propiedad con valor `true` (por defecto) en un mismo array.
          * **metric_stat**: (opcional) objeto con opciones relacionadas con la consulta a ejecutar para la obtención de los datos. No es posible dar valor a esta propiedad al mismo tiempo que a `expression`, pero una de ellas debe tenerlo. Tiene las siguientes propiedades:
            * **stat**: (requerida) la operación que se realiza con los datos obtenidos por la consulta (expresada por `namespace`, `metric_name`, `unit` y `dimensions`), para devolver el valor de la métrica. Los valores permitidos son:
              * `Sum`
              * `Average`
              * `Minimum`
              * `Maximum`
              * `SampleCount`
            * **namespace**: (requerida) nombre del Namespace. Este módulo no comprueba la validez de esta propiedad.
            * **metric_name**: (requerida) nombre de la métrica, dentro del Namespace indicado, que se quiere obtener. Este módulo no comprueba la validez de esta propiedad.
            * **period**: (opcional) cantidad de segundos en que se obtienen datos nuevos. Por defecto vale 300.
            * **unit**: (opcional) la unidad en que se mide la métrica. Este módulo no comprueba la validez de esta propiedad.
            * **dimensions**: (opcional) objeto con una dimensión a aportar para el filtrado de los datos que contiene la métrica.
              * **name**: (requerida) nombre de la dimensión.
              * **value**: (requerida) valor que la dimensión debe tener para que los datos sean devueltos.
          * **expression**: (opcional) una string con la expresión en el lenguaje de consulta de Cloudwatch. Este módulo no comprueba la validez de las strings proporcionadas. No es posible dar valor a esta propiedad al mismo tiempo que a `metric_stat`, pero una de ellas debe tenerlo.
        * **tags**: (opcional) map de strings con etiquetas para la málarma de Cloudwatch.
    * **step_scaling**: (opcional) si se da valor a esta propiedad, la política será de autoescalado por pasos. No puede tener valor al mismo tiempo que `simple_scaling` o `target_tracking_scaling`.
      * **adjustment**: (requerida) objeto con opciones sobre el ajuste de la capacidad del ASG.
        * **value**: (requerida) el ajuste numérido que se realiza sobre la capacidad actual del ASG. Dependiendo del valor de `type` este valor tiene una repercusión diferente:
          * `ChangeInCapacity`: se altera la capacidad actual en función de `value`, o bien aumentando la cantidad (si es un número positivo) o bien reduciéndola (si es un número negativo).
          * `ExactCapacity`: la capacidad pasa a ser el valor indicado en `value`.
          * `PercentChangeInCapacity`: similar a `ChangeInCapacity`, solo que los cambios son expresados en porcentajes, por lo que debe ser un número entre -100 y 100.
        * **steps**: (requerida) array de objetos, donde cada uno representa un Step. Las opciones de cada Step son:
          * **lower_bound**: (opcional) valor numérico donde se indica el valor mínimo que debe tener la diferencia entre el valor de la alerta de Cloudwatch y su Threshold para que este Step concreto se active. Si no tiene valor, se considera menos infinito.
          * **upper_bound**: (opcional) valor numérico donde se indica el valor máximo que debe tener la diferencia entre el valor de la alerta de Cloudwatch y su Threshold para que este Step concreto se active. Si no tiene valor, se considera más infinito.
          * **value**: (requerida) el ajuste numérido que se realiza sobre la capacidad actual del ASG. Dependiendo del valor de `type` este valor tiene una repercusión diferente:
            * `ChangeInCapacity`: se altera la capacidad actual en función de `value`, o bien aumentando la cantidad (si es un número positivo) o bien reduciéndola (si es un número negativo).
            * `ExactCapacity`: la capacidad pasa a ser el valor indicado en `value`.
            * `PercentChangeInCapacity`: similar a `ChangeInCapacity`, solo que los cambios son expresados en porcentajes, por lo que debe ser un número entre -100 y 100.
          Tener en cuenta que, para componer correctamente un array de Steps, deben cumplirse las siguientes características:
            * Debe haber al menos un Step declarado.
            * Las propiedades `lower_bound` y `upper_bound` de los Steps deben utilizarse para, conjuntamente entre todos los declarados en un mismo array, cubrir o bien el rango desde 0 hasta más infinito, desde 0 hasta menos infinito, o desde menos infinito hasta más infinito. Por tanto, en todo array de Steps, debe haber o bien uno con `lower_bound = null` (menos infinito), o bien uno con `upper_bound = null` (más infinito), o bien de ambos.
            * El rango de un Step no debe pisar al de otro. Por tanto, si se declara más de uno en un mismo array, deben encadenarse de manera que el parámetro `upper_bound` de uno coincida con `lower_bound` del siguiente. También quiere decir que, en un mismo array, solamente un Step puede tener `lower_bound = null`, y solo uno puede tener `upper_bound = null`.
        * **type**: (opcional) el tipo de ajuste que se realiza ante acciones de autoescalado. Tiene los siguientes valores:
          * `ChangeInCapacity` (por defecto)
          * `ExactCapacity`
          * `PercentChangeInCapacity`
        * **min_magnitude**: (opcional) solo puede tener valor si `type = PercentChangeInCapacity`, y expresa el cambio mínimo sobre la capcidad que debe manifestarse en el Load Balancer, aunque el valor indicado en `value` no altere la capacidad del ASG lo suficiente para llegar a simbolizar un cambio.
      * **cloudwatch_alarm**: (requerida) el objeto que cuenta con las propiedades relacionadas con la alerta de Cloudwatch que asociar a la política.
        * **name**: (opcional) nombre para la alerta de Cloudwatch a crear. Si no se le da valor, se utiliza la sintaxis `<nombre_asg>_<nombre_politica>_alarm`.
        * **description**: (opcional) descripción de la alarma.
        * **comparison_operator**: (requerida) indica la operación que la alerta realiza para comprobar la relación entre el valor actual de la métrica o consulta de Cloudwatch, y el Threshold. Cuando la relación indicada se cumple, el estado de alarma se activa. Los posibles valores son:
          * `GreaterThanOrEqualToThreshold`
          * `GreaterThanThreshold`
          * `LessThanThreshold`
          * `LessThanOrEqualToThreshold`
          * `LessThanLowerOrGreaterThanUpperThreshold`
          * `LessThanLowerThreshold`
          * `GreaterThanUpperThreshold`
        * **threshold**: (requerida) el valor numérico que indica el punto que es analizado con respecto a la métrica o consulta, para comprobar si actualmente el estado es de alarma.
        * **evaluation_periods**: (opcional) valor numérico que indica la cantidad de veces seguidas que la relación entre la métrica y el threshold coincide con la indicada en `comparison_operator` para que se active el estado de alarma.
        * **actions_linked**: (opcional) un objeto con opciones sobre el enlazado de esta política de autoescalado con otros estados de la métrica de Cloudwatch aparte del de alarma.
          * **insufficient_data**: (opcional) valor booleano que, cuando vale `true`, enlaza a esta política de autoescalado con la alerta de Cloudwatch no solo en el estado de alarma, sino también en el estado `insufficient_data`.
          * **ok**: (opcional) valor booleano que, cuando vale `true`, enlaza a esta política de autoescalado con la alerta de Cloudwatch no solo en el estado de alarma, sino también en el estado `ok`. No se recomienda el uso de esta opción, ya que indicaría que la política estaría permanentemente escalando, tanto en el estado de alarma (al que siempre está enlazada) como en el estado ok. 
        * **custom_metrics**: (requerida) array de objetos donde se indican la métrica o métricas de Cloudwatch que retornan datos a ser analizados y comparados con el Threshold. Todos los objetos de un mismo array comparten contexto y trabajan conjuntamente. Cada objeto tiene las siguientes opciones:
          * **id**: (requerida) una string que identifica a cada métrica en un array `custom_metrics`, y puede ser referenciado por otras métricas de su mismo array para la obtención de datos y un control preciso sobre la obtención de los datos.
          * **label**: (opcional) descripción de la métrica.
          * **return_data**: (opcional) un valor booleano que indica si el valor retornado por este objeto de métrica es el retornado, y por tanto el utilizado para las comparaciones con el Threshold. Solamente un objeto de métrica puede tener esta propiedad con valor `true` (por defecto) en un mismo array.
          * **metric_stat**: (opcional) objeto con opciones relacionadas con la consulta a ejecutar para la obtención de los datos. No es posible dar valor a esta propiedad al mismo tiempo que a `expression`, pero una de ellas debe tenerlo. Tiene las siguientes propiedades:
            * **stat**: (requerida) la operación que se realiza con los datos obtenidos por la consulta (expresada por `namespace`, `metric_name`, `unit` y `dimensions`), para devolver el valor de la métrica. Los valores permitidos son:
              * `Sum`
              * `Average`
              * `Minimum`
              * `Maximum`
              * `SampleCount`
            * **namespace**: (requerida) nombre del Namespace. Este módulo no comprueba la validez de esta propiedad.
            * **metric_name**: (requerida) nombre de la métrica, dentro del Namespace indicado, que se quiere obtener. Este módulo no comprueba la validez de esta propiedad.
            * **period**: (opcional) cantidad de segundos en que se obtienen datos nuevos. Por defecto vale 300.
            * **unit**: (opcional) la unidad en que se mide la métrica. Este módulo no comprueba la validez de esta propiedad.
            * **dimensions**: (opcional) objeto con una dimensión a aportar para el filtrado de los datos que contiene la métrica.
              * **name**: (requerida) nombre de la dimensión.
              * **value**: (requerida) valor que la dimensión debe tener para que los datos sean devueltos.
          * **expression**: (opcional) una string con la expresión en el lenguaje de consulta de Cloudwatch. Este módulo no comprueba la validez de las strings proporcionadas. No es posible dar valor a esta propiedad al mismo tiempo que a `metric_stat`, pero una de ellas debe tenerlo.
        * **tags**: (opcional) map de strings con etiquetas para la málarma de Cloudwatch.        
    * **target_tracking_scaling**: (opcional) si se da valor a esta propiedad, la política será de autoescalado por pasos. No puede tener valor al mismo tiempo que `simple_scaling` o `step_scaling`.
      * **target_value**: (requerida) el valor numérico de la métrica al que la política de autoescalado tratará de mantenerse cerca, escalando la capacidad del Autoscaling Group como convenga.
      * **disable_scale_in**: (opcional) valor booleano con que se indica si el escalado negativo (es decir, reducir la cantidad de instancias) está permitido. Por defecto vale `false`, por lo que es posible eliminar instancias del ASG.
      * **predefined_metric**: (opcional) objeto con opciones relacionadas con la métrica utilizada por la política para el autoescalado. En este caso con propiedades y valores predefinidos. No puede tener valor al mismo tiempo que `custom_metrics`, pero uno de los dos objetos debe ser declarado.
        * **type**: (requerida) string con el tipo de métrica que se desea utilizar. Los valores permitidos son:
          * `ASGAverageCPUUtilization`
          * `ASGAverageNetworkOut`
          * `ASGAverageNetworkIn`
          * `ALBRequestCountPerTarget`
        * **resource_label**: (opcional) un objeto donde se indican el nombre del Load Balancer y el Target Group cuyas métricas nutren a la política. Solo debe tener valor cuando `type = ALBRequestCountPerTarget`.
          * **load_balancer_name**: (requerida) string con el nombre del Load Balancer. Debe ser uno que utilice a este ASG como pool de instancias en alguno de sus listeners de tipo `forward`.
          * **target_group_name**: (requerida) nombre del Target Group. Debe ser uno enlazado al LB indicado en `load_balancer_name`, y que utilice como target a este ASG.
        * **custom_metrics**: (opcional) array de objetos con opciones para configurar una métrica de Cloudwatch personalizada que será analizada por la política periódicamente para realizar el autoescalado según convenga. Todos los objetos de un mismo array comparten contexto y trabajan conjuntamente. Cada objeto tiene las siguientes opciones:
          * **id**: (requerida) una string que identifica a cada métrica en un array `custom_metrics`, y puede ser referenciado por otras métricas de su mismo array para la obtención de datos y un control preciso sobre la consulta.
          * **label**: (opcional) descripción de la métrica.
          * **return_data**: (opcional) un valor booleano que indica si el valor retornado por este objeto de métrica es el retornado, y por tanto el utilizado para las comparaciones con el Threshold. Solamente un objeto de métrica puede tener esta propiedad con valor `true` (por defecto) en un mismo array.
          * **metric_stat**: (opcional) objeto con opciones relacionadas con la consulta a ejecutar para la obtención de los datos. No es posible dar valor a esta propiedad al mismo tiempo que a `expression`, pero una de ellas debe tenerlo. Tiene las siguientes propiedades:
            * **stat**: (requerida) la operación que se realiza con los datos obtenidos por la consulta (expresada por `namespace`, `metric_name`, `unit` y `dimensions`), para devolver el valor de la métrica. Los valores permitidos son:
              * `Sum`
              * `Average`
              * `Minimum`
              * `Maximum`
              * `SampleCount`
            * **namespace**: (requerida) nombre del Namespace. Este módulo no comprueba la validez de esta propiedad.
            * **metric_name**: (requerida) nombre de la métrica, dentro del Namespace indicado, que se quiere obtener. Este módulo no comprueba la validez de esta propiedad.
            * **period**: (opcional) cantidad de segundos en que se obtienen datos nuevos. Por defecto vale 60, y debe valer o bien 10, o bien 30, o bien 60.
            * **dimensions**: (opcional) objeto con una dimensión a aportar para el filtrado de los datos que contiene la métrica.
              * **name**: (requerida) nombre de la dimensión.
              * **value**: (requerida) valor que la dimensión debe tener para que los datos sean devueltos.
          * **expression**: (opcional) una string con la expresión en el lenguaje de consulta de Cloudwatch. Este módulo no comprueba la validez de las strings proporcionadas. No es posible dar valor a esta propiedad al mismo tiempo que a `metric_stat`, pero una de ellas debe tenerlo.
  * **predictive_policies**: (opcional) map donde se incluye la configuración de políticas de autoescalado predictivas para el ASG. Cada objeto que representa una política tiene las siguientes propiedades:
    * **enabled**: (opcional) valor booleano con que se habilita o deshabilita cada política individualmente. Por defecto vale `true`.
    * **act_on_scaling**: (opcional) valor booleano que, cuando vale `true`, indica que esta política concreta actúa sobre el autoescalado de instancias. Como máximo, una política predictiva debe tener esta propiedad valiendo `true`. El valor por defecto es `false`.
    * **instance_warmup**: (opcional) número de segundos en que las instancias del ASG no contribuyen a las métricas de CloudWatch que analizan el comportamiento de las mismas, inmediatamente tras haber sido lanzadas. Si no se le da valor, se utiliza el mismo que en `instance_config.default_instance_warmup`.
    * **scheduling_buffer_time**: (opcional) número de segundos que indica la antelación con que deberían lanzarse las instancias necesarias ante un evento predicho. Por defecto vale 300.
    * **forecast_reaching_max_capacity**: (opcional) objeto con opciones sobre el comportamiento de la política cuando se alcanza el máximo de capacidad del ASG, y se requiere continuar escalando.
      * **behavior**: (opcional) string con el comportamiento. Los valores permitidos son: 
        * `HonorMaxCapacity`: (por defecto) no se continúan creando instancias por encima del límite estipulado para el ASG.
        * `IncreaseMaxCapacity`: se continúan creando instancias por encima del límite estipulado para el ASG.
      * **buffer**: (opcional) porcentaje del buffer de capacidad que es utilizado cuando se alcanza el máximo de capacidad del ASG. Debe ser un número entre 0 y 100.
    * **metric_config**: (requerida) objeto con opciones para la configuración de la métrica a utilizar y el autoescalado.
      * **target_value**: (requerida) valor numérico al que la métrica tratará de acercarse, actuando sobre la cantidad de instancias pertenecientes al ASG para lograrlo.
      * **load_spec**: (opcional) objeto con opciones para la obtención de la métrica que define la carga de trabajo total que debe gestionar el conjunto de instancias. Este objeto debe tener valor al mismo tiempo que `scaling_spec`, y es excluyente con `pair_spec`. Es necesario dar valor o bien a su opción `predefined` o a `custom_data_queries`, pero no a ambas simultáneamente.
        * **predefined**: (opcional) si se da valor a este objeto, la métrica es obtenida con consultas predefinidas.
          * **metric_type**: (requerida) el tipo de métrica a utilizar. Los valores permitidos son:
            * `ASGTotalCPUUtilization`
            * `ASGTotalNetworkIn`
            * `ASGTotalNetworkOut`
            * `ALBTargetGroupRequestCount`
          * **resource_label**: (requerida) un objeto donde se indican el nombre del Load Balancer y el Target Group cuyas métricas nutren a la política.
            * **load_balancer_name**: (requerida) string con el nombre del Load Balancer. Debe ser uno que utilice a este ASG como pool de instancias en alguno de sus listeners de tipo `forward`.
            * **target_group_name**: (requerida) nombre del Target Group. Debe ser uno enlazado al LB indicado en `load_balancer_name`, y que utilice como target a este ASG.
        * **custom_data_queries**: (opcional) array de objetos con opciones para configurar una métrica de Cloudwatch personalizada que será analizada por la política periódicamente para realizar el autoescalado según convenga. Todos los objetos de un mismo array comparten contexto y trabajan conjuntamente. Cada objeto tiene las siguientes opciones:
          * **id**: (requerida) una string que identifica a cada métrica en un array `custom_data_queries`, y puede ser referenciado por otras métricas de su mismo array para la obtención de datos y un control preciso sobre la consulta.
          * **label**: (opcional) descripción de la métrica.
          * **return_data**: (opcional) un valor booleano que indica si el valor retornado por este objeto de métrica es el retornado, y por tanto el utilizado para las comparaciones con el Threshold. Solamente un objeto de métrica puede tener esta propiedad con valor `true` (por defecto) en un mismo array.
          * **metric_stat**: (opcional) objeto con opciones relacionadas con la consulta a ejecutar para la obtención de los datos. No es posible dar valor a esta propiedad al mismo tiempo que a `expression`, pero una de ellas debe tenerlo. Tiene las siguientes propiedades:
            * **stat**: (requerida) la operación que se realiza con los datos obtenidos por la consulta (expresada por `namespace`, `metric_name` y `dimensions`), para devolver el valor de la métrica. Los valores permitidos son:
              * `Sum`
              * `Average`
              * `Minimum`
              * `Maximum`
              * `SampleCount`
            * **namespace**: (requerida) nombre del Namespace. Este módulo no comprueba la validez de esta propiedad.
            * **metric_name**: (requerida) nombre de la métrica, dentro del Namespace indicado, que se quiere obtener. Este módulo no comprueba la validez de esta propiedad.
            * **period**: (opcional) cantidad de segundos en que se obtienen datos nuevos. Por defecto vale 300.
            * **unit**: (opcional) string con la unidad de la métrica. Este módulo no comprueba la validez de esta propiedad.
            * **dimensions**: (opcional) objeto con una dimensión a aportar para el filtrado de los datos que contiene la métrica.
              * **name**: (requerida) nombre de la dimensión.
              * **value**: (requerida) valor que la dimensión debe tener para que los datos sean devueltos.
          * **expression**: (opcional) una string con la expresión en el lenguaje de consulta de Cloudwatch. Este módulo no comprueba la validez de las strings proporcionadas. No es posible dar valor a esta propiedad al mismo tiempo que a `metric_stat`, pero una de ellas debe tenerlo.
      * **scaling_spec**: (opcional) objeto con opciones para la obtención de la métrica que define la carga de trabajo por cada instancia del ASG, y es utilizada para predecir la cantidad de instancias que será necesaria para alcanzar un cierto `target_value`. Este objeto debe tener valor al mismo tiempo que `load_spec`, y es excluyente con `pair_spec`. Es necesario dar valor o bien a su opción `predefined` o a `custom_data_queries`, pero no a ambas simultáneamente.
        * **predefined**: (opcional) si se da valor a este objeto, la métrica es obtenida con consultas predefinidas.
          * **metric_type**: (requerida) el tipo de métrica a utilizar. Los valores permitidos son:
            * `ASGAverageCPUUtilization`
            * `ASGAverageNetworkIn`
            * `ASGAverageNetworkOut`
            * `ALBRequestCountPerTarget`
          * **resource_label**: (requerida) un objeto donde se indican el nombre del Load Balancer y el Target Group cuyas métricas nutren a la política.
            * **load_balancer_name**: (requerida) string con el nombre del Load Balancer. Debe ser uno que utilice a este ASG como pool de instancias en alguno de sus listeners de tipo `forward`.
            * **target_group_name**: (requerida) nombre del Target Group. Debe ser uno enlazado al LB indicado en `load_balancer_name`, y que utilice como target a este ASG.
        * **custom_data_queries**: (opcional) array de objetos con opciones para configurar una métrica de Cloudwatch personalizada que será analizada por la política periódicamente para realizar el autoescalado según convenga. Todos los objetos de un mismo array comparten contexto y trabajan conjuntamente. Cada objeto tiene las siguientes opciones:
          * **id**: (requerida) una string que identifica a cada métrica en un array `custom_data_queries`, y puede ser referenciado por otras métricas de su mismo array para la obtención de datos y un control preciso sobre la consulta.
          * **label**: (opcional) descripción de la métrica.
          * **return_data**: (opcional) un valor booleano que indica si el valor retornado por este objeto de métrica es el retornado, y por tanto el utilizado para las comparaciones con el Threshold. Solamente un objeto de métrica puede tener esta propiedad con valor `true` (por defecto) en un mismo array.
          * **metric_stat**: (opcional) objeto con opciones relacionadas con la consulta a ejecutar para la obtención de los datos. No es posible dar valor a esta propiedad al mismo tiempo que a `expression`, pero una de ellas debe tenerlo. Tiene las siguientes propiedades:
            * **stat**: (requerida) la operación que se realiza con los datos obtenidos por la consulta (expresada por `namespace`, `metric_name`, `unit` y `dimensions`), para devolver el valor de la métrica. Los valores permitidos son:
              * `Sum`
              * `Average`
              * `Minimum`
              * `Maximum`
              * `SampleCount`
            * **namespace**: (requerida) nombre del Namespace. Este módulo no comprueba la validez de esta propiedad.
            * **metric_name**: (requerida) nombre de la métrica, dentro del Namespace indicado, que se quiere obtener. Este módulo no comprueba la validez de esta propiedad.
            * **period**: (opcional) cantidad de segundos en que se obtienen datos nuevos. Por defecto vale 300.
            * **unit**: (opcional) string con la unidad de la métrica. Este módulo no comprueba la validez de esta propiedad.
            * **dimensions**: (opcional) objeto con una dimensión a aportar para el filtrado de los datos que contiene la métrica.
              * **name**: (requerida) nombre de la dimensión.
              * **value**: (requerida) valor que la dimensión debe tener para que los datos sean devueltos.
          * **expression**: (opcional) una string con la expresión en el lenguaje de consulta de Cloudwatch. Este módulo no comprueba la validez de las strings proporcionadas. No es posible dar valor a esta propiedad al mismo tiempo que a `metric_stat`, pero una de ellas debe tenerlo.
      * **pair_spec**: (opcional) objeto con opciones para la obtención tanto de la métrica de definición de carga como de escalado en un solo paso, en lugar de definirlas por separado con `load_spec` y `scaling_spec` respectivamente. Si se da valor a este objeto, `load_spec` y `scaling_spec` no deben tenerlo.
        * **metric_type**: (requerida) el tipo de métrica a utilizar. Los valores permitidos son:
          * `ASGCPUUtilization`
          * `ASGNetworkIn`
          * `ASGNetworkOut`
          * `ALBRequestCount`
        * **resource_label**: (requerida) un objeto donde se indican el nombre del Load Balancer y el Target Group cuyas métricas nutren a la política.
          * **load_balancer_name**: (requerida) string con el nombre del Load Balancer. Debe ser uno que utilice a este ASG como pool de instancias en alguno de sus listeners de tipo `forward`.
          * **target_group_name**: (requerida) nombre del Target Group. Debe ser uno enlazado al LB indicado en `load_balancer_name`, y que utilice como target a este ASG.
* **placement**: (requerida) objeto con opciones sobre la ubicación de las instancias creadas para el ASG.
  * **subnets**: (requerida) map de objetos donde se definen las subredes en que se crearán las instancias. Debe indicarse al menos una subred, y cada objeto tiene las siguientes propiedades:
    * **id**: (requerida) el ID de la subred. Debe ser único dentro del mismo map.
* **instance_config**: (requerida) objeto con opciones sobre la configuración de las instancias creadas para el ASG.
  * **launch_template**: (requerida) objeto con configuración para la elección del Launch Template a utilizar.
    * **name**: (requerida) nombre del Launch Template a utilizar cada vez que se lanza una instancias nueva. Debe ser el nombre de una LT declarada en `launch_template_config`.
    * **version_behavior**: (opcional) string con el comportamiento del ASG cuando la última versión de la Launch Template utilizada cambia (es decir, cada vez que el código Terraform del módulo es aplicado). Los valores permitidos son:
      * `always_instance_refresh`: (por defecto) cada vez que la Launch Template cambia su identificador de la última versión, el ASG realiza un refresco de las instancias con la última configuración del LT. Este modo asegura que los cambios realizados al LT siempre van a ser aplicados inmediatamente, pero ejecuta refrescos innecesarios, ya que, incluso cuando el Launch Template no es alterado, como al aplicar el código Terraform la última versión cambia, se realiza un refresco.
      * `latest_version`: si se utiliza este modo, no se ejecutará un refresco de instancias cada vez que el código Terraform es aplicado, sino que, a medida que las instancias del ASG vayan siendo remplazadas, bien por su estado de salud o bien por acciones de escalado, se utilizará la última versión del Launch Template.
      * `version:`: en este caso se sigue la sintaxis `version:<numero_version>`, y en ese caso se utilizará una versión concreta de la Launch Template. No se recomienda este método, porque el módulo no comprueba si el valor introducido corresponde con una versión existente.
  * **default_warmup**: (opcional) período en segundos en que las instancias, tras haber sido recién lanzadas, no contribuyen a las métricas de Cloudwatch del ASG. Por defecto vale 30.
  * **max_lifetime**: (opcional) tiempo máximo en segundos, que una instancia puede estar en servicio. El valor por defecto es 0, que desactiva el límite, y puede ser o bien 0, o bien un número entre 86400 y 31536000.
  * **improved_metrics_granularity**: (opcional) valor booleano con que se activa o desactiva el acortamiento del período de obtención de métricas del ASG. Cuando vale `true`, el período pasa a ser de 5 a 1 minuto. EL valor por defecto es `false`.
   * **mixed_instances**: (opcional) objeto con opciones relativas a Mixed Instances, que permite configurar el ASG para tener distintos tipos de instancias asociadas, incluso tanto bajo demanda como Spot.
    * **specification**: (requerida) objeto donde se definen los tipos de instancia a utilizar en el ASG. Puede darse valor solamente a una de las propiedades de este objeto, que indican los métodos en que pueden indicarse los tipos de instancias.
      * **types**: array de objetos donde en cada objeto se especifica un tipo de instancia a utilizar de manera explícita. Las propiedades de cada objeto son:
        * **type**: (requerida) nombre del tipo de instancia.
        * **weighted_capacity**: (opcional) valor numérico que indica cuánto aporta el tipo de instancia indicado a la capacidad total del ASG.
      * **requirements**: objeto donde se indica una serie de condiciones sobre el hardware o las prestaciones que deben cumplir los tipos de instancias para ser utilizables. El resultado será un conjunto de tipos de instancias no indicados de manera explícita, sino que cumplen con las especificaciones definidas por las opciones de este objeto:
        * **cpu**: (requerida) objeto con condiciones sobre la CPU:
          * **count**: (requerida) objeto con condiciones sobre la cantidad de Cores de CPU:
            * **min**: (requerida) la cantidad mínima de cores de CPU que debe tener el tipo de instancia para ser seleccionado.
            * **max**: (opcional) la cantidad máxima de cores de CPU que debe tener el tipo de instancia para ser seleccionado.
          * **manufacturers**: (opcional) array de strings, donde cada posición es uno de los fabricantes de CPUs que los tipos de instancia pueden tener para ser seleccionados. Los valores permitidos son:
            * `amazon-web-services`
            * `amd`
            * `intel`
        * **memory**: (requerida) objeto con condiciones sobre la memoria RAM:
          * **size_mib**: (requerida) objeto con condiciones sobre el tamaño de la memoria RAM:
            * **min**: (requerida) la cantidad mínima de RAM en MiB que debe tener el tipo de instancia para ser seleccionado.
            * **max**: (opcional) la cantidad máxima de RAM en MiB que debe tener el tipo de instancia para ser seleccionado.
          * **gib_per_cpu**: (opcional) objeto con condiciones sobre el tamaño de la RAM respecto a la cantidad de cores de CPU.
            * **min**: (opcional) la cantidad mínima de GiB de RAM por cada core de CPU que debe tener el tipo de instancia para ser seleccionado. Puede indicarse un número decimal.
            * **max**: (opcional) la cantidad máxima de GiB de RAM por cada core de CPU que debe tener el tipo de instancia para ser seleccionado. Puede indicarse un número decimal.
        * **accelerator**: (opcional) objeto con opciones relacionadas con aceleradores, como GPUs o FPGAs.
          * **count**: (opcional) objeto con condiciones sobre la cantidad de aceleradores:
            * **min**: (opcional) la cantidad mínima de aceleradores que debe tener el tipo de instancia para ser seleccionado.
            * **max**: (opcional) la cantidad máxima de aceleradores que debe tener el tipo de instancia para ser seleccionado.
          * **manufacturers**: (opcional) array de strings, donde cada posición es uno de los fabricantes de aceleradores que los tipos de instancia pueden tener para ser seleccionados. Los valores permitidos son:
            * `amazon-web-services`
            * `amd`
            * `nvidia`
            * `xilinx`
          * **memory_mib**: (opcional) objeto con condiciones sobre el tamaño de la memoria de los aceleradores:
            * **min**: (opcional) la cantidad mínima de memoria en MiB que deben tener los aceleradores disponibles para el tipo de instancia para ser seleccionado.
            * **max**: (opcional) la cantidad máxima de memoria en MiB que deben tener los aceleradores disponibles para el tipo de instancia para ser seleccionado.
          * **types**: (opcional) array de strings, donde cada posición es uno de los tipos de aceleradores que los tipos de instancia pueden tener para ser seleccionados. Los valores permitidos son:
            * `fpga`
            * `gpu`
            * `inference`
        * **bare_metal**: (opcional) string donde se indica si se quieren utilizar las instancias de tipo Bare Metal. Los valores permitidos son:
          * `included`
          * `required`
          * `excluded` (por defecto)
        * **burstable_performance**: (opcional) string donde se indica si se quieren utilizar las instancias de tipo Burstable Performance. Los valores permitidos son:
          * `included`
          * `required`
          * `excluded` (por defecto)
        * **instance_generations**: (opcional) array de strings donde se indican las generaciones que deben tener los tipos de instancia para ser utilizables. Los valores permitidos son:
          * `current`
          * `previous` 
        * **instance_types**: (opcional) objeto donde se incluyen dos condiciones mutuamente excluyentes, es decir, no pueden tener valor a la vez:
          * **allowed**: array de strings donde se incluyen expresiones (incluso expresiones regulares) para indicar los tipos de instancia entre los que debe escogerse. Por ejemplo, indicar en una posición `c5*` incluye a todos los tipos de instancia cuyo nombre comience por `c5`, incluyendo la familia `c5d.*`.
          * **excluded**: array de strings donde se incluyen expresiones (incluso expresiones regulares) para indicar los tipos de instancia que quedan excluidos de la selección. Por ejemplo, indicar en una posición `c5*` incluye a todos los tipos de instancia cuyo nombre comience por `c5`, incluyendo la familia `c5d.*`.
        * **require_hibernate_support**: (opcional) valor booleano donde se indica si el tipo de instancia debe soportar el estado de hibernación. El valor por defecto es `false`.
        * **ebs_bandwidth_mbps**: (opcional) objeto con condiciones sobre el ancho de banda disponible para operaciones EBS.
          * **min**: (opcional) el ancho de banda mínimo, en MiB, que debe soportar el tipo de instancia a la hora de realizar operaciones de almacenamiento con EBS para ser elegible.
          * **max**: (opcional) el ancho de banda máximo, en MiB, que debe soportar el tipo de instancia a la hora de realizar operaciones de almacenamiento con EBS para ser elegible.
        * **local_storage**: (opcional) objeto con condiciones relacionadas con la presencia de almacenamiento en el propio hardware donde la instancia está siendo ejecutada.
          * **spec**: (opcional) string donde se indica si los tipos de instancia que cuentan con almacenamiento local son elegibles. Los valores permitidos son:
            * `included` (por defecto)
            * `required`
            * `excluded`
          * **types**: (opcional) array de strings donde cada posición indica uno de los tipos de almacenamiento local que deben tener los tipos de instancia para ser elegibles. Los valores permitidos son:
            * `ssd`
            * `hdd`
          * **total_size_gb**: (opcional) objeto con condiciones sobre la cantidad de almacenamiento total disponible:
            * **min**: (opcional) la cantidad mínima de almacenamiento local en GB que debe tener el tipo de instancia para ser elegible.
            * **max**: (opcional) la cantidad máxima de almacenamiento local en GB que debe tener el tipo de instancia para ser elegible.
        * **network**: (opcional) objeto con condiciones sobre las prestaciones en cuando a networking.
          * **bandwidth_gbps**: (opcional) objeto con condiciones sobre el ancho de banda de red que los tipos de instancia deben soportar.
            * **min**: (opcional) el ancho de banda mínimo en GBPS que los tipos de instancia deben soportar para ser elegibles.
            * **max**: (opcional) el ancho de banda máximo en GBPS que los tipos de instancia deben soportar para ser elegibles.
          * **interface_count**: (opcional) objeto con condiciones sobre la cantidad de interfaces de red que deben tener los tipos de instancia.
            * **min**: (opcional) la cantidad mínima de interfaces de red que los tipos de instancia deben tener para ser elegibles.
            * **max**: (opcional) la cantidad máxima de interfaces de red que los tipos de instancia deben tener para ser elegibles.
        * **spot_max_price**: (opcional) objeto con condiciones donde se especifica de distintas maneras el precio máximo a pagar por instancias de tipo Spot. Solo debe darse valor a una de sus propiedades a la vez:
          * **percentage_of_on_demand_optimal_price**: (opcional) el precio máximo a pagar por instancias de tipo Spot, indicado como un porcentaje del precio del mismo tipo de instancia en modo bajo demanda. Se recomienda utilizar esta propiedad en lugar de `percentage_over_spot_lowest_price`. El valor es una string, donde o bien se indica la cláusula `disabled`, lo que da un valor excesivamente alto, haciendo que esta condición quede a todos efectos deshabilitada, o bien un número.
          * **percentage_over_spot_lowest_price**: (opcional) el precio máximo a pagar por instancias de tipo Spot, expresado como un porcentaje sobre el precio del tipo de instancia seleccionado por el resto de condiciones, cuyo precio en instancias de tipo Spot sea el menor. Es decir, si damos el valor 20, se seleccionarán los tipos de instancia cuyo precio en modo Spot sea el mínimo, y un 120% de dicho valor (donde el 100% es el precio mínimo). El valor es una string, donde o bien se indica la cláusula `disabled`, lo que da un valor excesivamente alto, haciendo que esta condición quede a todos efectos deshabilitada, o bien un número.
        * **on_demand_max_price**: (opcional) objeto con condiciones donde se especifica de distintas maneras el precio máximo a pagar por instancias en modo bajo demanda.
          * **percentage_over_lowest_price**: (opcional) el precio máximo a pagar por instancias bajo demanda, expresado como un porcentaje sobre el precio del tipo de instancia seleccionado por el resto de condiciones, cuyo precio en instancias bajo demanda sea el menor. Es decir, si damos el valor 20, se seleccionarán los tipos de instancia cuyo precio en modo bajo demanda sea el mínimo, y un 120% de dicho valor (donde el 100% es el precio mínimo). El valor es una string, donde o bien se indica la cláusula `disabled`, lo que da un valor excesivamente alto, haciendo que esta condición quede a todos efectos deshabilitada, o bien un número.
    * **distribution**: (opcional) objeto con configuración sobre las estrategias a seguir a la hora de crear instancias.
        * **on_demand_base_capacity**: (opcional) valor numérico donde se indica una cantidad de instancias de la plantilla que siempre serán creadas bajo demanda. Por defecto vale 0, y no debe ser un número mayor a la capacidad máxima del ASG.
        * **on_demand_added_capacity**: (requerida) objeto con opciones sobre las instancias creadas bajo demanda una vez se ha creado la cantidad indicada en `on_demand_base_capacity`.
          * **percentage**: (requerida) un número entre 0 y 100 donde se indica la cantidad de instancias por encima de la capacidad base que deben ser creadas bajo demanda. Dar como valor 100 indica que todas las instancias de la plantilla serán bajo demanda; un 0, que solamente la cantidad indicada en `on_demand_base_capacity` serán bajo demanda, todas las demás serán creadas en modo Spot; un valor intermedio hace que parte de la capacidad añadida sea bajo demanda, y parte en modo Spot. 
          * **allocation_strategy**: (opcional) string donde se indica la estrategia a seguir por el ASG para la creación de nuevas instancias bajo demanda. Los valores permitidos son:
            * `prioritized` (no puede darse este valor si se han indicado los tipos de instancia elegibles a través de `mixed_instances.specification.requirements`)
            * `lowest-price` (por defecto)
        * **spot_added_capacity**: (opcional) objeto con opciones sobre las instancias creadas en modo Spot una vez se ha creado la cantidad indicada en `on_demand_base_capacity`.
          * **allocation_strategy**: (opcional) string donde se indica la estrategia a seguir por el ASG para la creación de nuevas instancias de tipo Spot. Los valores permitidos son:
            * `price-capacity-optimized` (por defecto)
            * `capacity-optimized`
            * `lowest-price` (existe un bug en el provider `aws`, que hace que, cuando se configura un ASG con `allocation_strategy = lowest-price` [bien sea durante la creación del mismo, o editándolo tras haberlo creado], al reconfigurar esta propiedad para que tenga cualquier otro valor, el módulo queda esperando permanentemente y acaba fallando por timeout, debido a que su propiedad `instance_pools` [que solo puede tener valor cuando `allocation_strategy = lowest-price`] sigue teniendo un valor a pesar de no ser indicado)
          * **max_price**: (opcional) el precio máximo a pagar por instancias de tipo Spot.
          * **instance_pools**: (opcional) un número entre 1 y 20 que indica la cantidad de Pools de instancias entre las que se debe elegir para la creación de instancias. Se seleccionarán aquellas cuyo precio sea menor hasta llegar a la cantidad indicada, por tanto un número menor implica una mayor probabilidad de interrupción de las instancias. Solamente puede tener valor cuando `allocation_strategy = lowest-price`.
          * **capacity_rebalance**: (opcional) valor booleano donde se indica si el Capacity Rebalance está activado. Por defecto vale `true`, aunque debe valer `false` en caso de que `allocation_strategy = lowest-price`.
  * **health_check_config**: (opcional) objeto con opciones sobre el health check para comprobar si las instancias están en servicio.
    * **type**: (opcional) tipo de health check. Puede tener los valores:
      * `EC2` (por defecto)
      * `ELB` (recomendado, ya que hace que las instancias que fallan los health checks de Target Groups sean reemplazadas, aunque no es el valor por defecto porque obligaría al usuario del módulo a crear un Target Group y un Load Balancer y asignarlo, que puede no ser la intención)
    * **grace_period**: (opcional) período en segundos en que las instancias recién lanzadas tienen permitido fallar los health checks sin ser retiradas del servicio.
  * **instance_refresh**: (opcional) objeto con opciones relacionadas con el refresco de instancias. Es decir, la recreación de todas las instancias del ASG, motivado por cambios en alguna configuración.
    * **enabled**: (opcional) valor booleano que habilita o deshabilita el refresco automático. Por defecto vale `true`.
    * **triggers**: (opcional) array de strings donde se incluyen nombres de propiedades del objeto `aws_autoscaling_group` que, cuando son alteradas, deben provocar un refresco. Por defecto vale `["launch_template"]`. El módulo no comprueba la validez de los valores introducidos.
    * **preferences**: (opcional) objeto con configuración específica sobre el comportamiento del ASG al ejecutar un refresco:
      * **max_healthy_percentage**: (opcional) número entre 100 y 200 que representa el porcentaje de la flota de instancias que será gestionado durante un refresco, en relación a `capacity.max_size`.
      * **min_healthy_percentage**: (opcional) número entre 0 y 100 que representa el porcentaje de la flota de instancias que debe mantenerse saludable durante un refresco.
      * **checkpoint_percentages**: (opcional) array con valores numéricos entre 0 y 100 donde tendrán lugar checkpoints. Por defecto no hay checkpoints.
      * **checkpoint_delay**: (opcional) número de segundos de período de espera tras haber llegado a un checkpoint.
      * **skip_matching**: (opcional) valor booleano que indica si aquellas instancias cuya configuración coincida con la que tendrían tras el refresco no deben ser recreadas. Por defecto vale `false`.
      * **auto_rollback**: (opcional) valor booleano con que se indica si se efectúa un rollback automáticamente a la configuración previa en caso de que el refresco falle. Por defecto vale `false`.
      * **cloudwatch_alarms**: (opcional) array con IDs de las alarmas de Cloudwatch que quieran ser enlazadas al refresco.
      * **scale_in_protected_instances**: (opcional) en caso de que en la flota haya instancias protegidas contra eliminación, esta propiedad define el comportamiento del ASG. Los valores permitidos son:
        * `Ignore` (por defecto)
        * `Wait`
        * `Refresh`
      * **standby_instances**: (opcional) en caso de que en la flota haya instancias en estado de standby, esta propiedad define el comportamiento del ASG. Los valores permitidos son:
        * `Ignore` (por defecto)
        * `Wait`
        * `Terminate`
* **lifecycle_hook_config**: (opcional) map de objetos que define Hooks para el ASG, tanto el inicial (cuando el ASG está siendo creado) como los comunes. Cada Hook tiene las siguientes propiedades:
  * **lifecycle_transition**: (requerida) el momento de la vida de una instancia EC2 en donde es iniciado el Hook. Los valores permitidos son:
    * `autoscaling:EC2_INSTANCE_LAUNCHING`
    * `autoscaling:EC2_INSTANCE_TERMINATING`
  * **initial_hook**: (opcional) valor booleano que indica si este Hook es el inicial. Como máximo un Hook puede tener esta propiedad valiendo `true`, aunque no se requiere que exista un Hook inicial. Por defecto vale `false`.
  * **timeout_or_failure_result**: (opcional) indica el comportamiento del ASG cuando el Hook llega al límite de tiempo, o falla por otras circunstancias. Puede valer:
    * `ABANDON` (por defecto)
    * `CONTINUE`
  * **timeout_seconds**: (opcional) segundos desde el inicio del Hook hasta que se acaba fallando por timeout. Por defecto vale 2000.
  * **notification**: (opcional) objeto con opciones relacionadas con la nitificación del resultado del Hook.
    * **target_arn**: (requerida) ARN del SNS Topic u otros recursos de AWS que deben recibir la notificación.
    * **role_arn**: (requerida) ARN del rol IAM que permite al ASG publicar en el SNS Topic u otro recurso. 
    * **metadata**: (opcional) string con metadatos añadidos a la notificación.
* **notifications**: (opcional) objeto con configuración sobre las notificaciones emitidas por el ASG ante distintos eventos.
  * **events**: (opcional) array de strings donde se indican los distintos eventos que ocurren durante el ciclo de vida del ASG que deben emitir notificaciones. Por defecto es un array vacío, y los valores permitidos son:
    * `autoscaling:EC2_INSTANCE_LAUNCH`
    * `autoscaling:EC2_INSTANCE_LAUNCH_ERROR`
    * `autoscaling:EC2_INSTANCE_TERMINATE`
    * `autoscaling:EC2_INSTANCE_TERMINATE_ERROR`
    * `autoscaling:TEST_NOTIFICATION`
  * **topic_arn**: (opcional) ARN del SNS Topic al que el ASG publica las notificaciones.
* **schedule**: (opcional) map con opciones relacionadas con acciones programadas que actúan sobre el escalado del ASG o bien en momentos concretos del tiempo, o bien en base a una recurrencia definida. Tener en cuenta que aquellos eventos introducidos en los valores de entrada cuya fecha de inicio (si tiene valor) ó fecha de fin (si tiene valor) estén en el pasado, son descartados. Esto permite contar en el código Terraform con un histórico de las acciones programadas que han sido declaradas en algún momento, sin que esto de lugar a errores. Aún así se recomienda que este map esté lo más limpio posible. Las opciones de cada objeto son las siguientes:
  * **capacity**: (opcional) opciones de configuración sobre la capacidad del ASG:
    * **min_size**: (opcional) si se le da valor, se sobrescribe el valor del ASG indicado en `capacity.min_size` por el indicado en esta propiedad. Puede valer cualquier número positivo, y -1 (por defecto), y en ese caso el valor original no es alterado.
    * **max_size**: (opcional) si se le da valor, se sobrescribe el valor del ASG indicado en `capacity.max_size` por el indicado en esta propiedad. Puede valer cualquier número positivo, y -1 (por defecto), y en ese caso el valor original no es alterado.
    * **desired_size**: (opcional) si se le da valor, se sobrescribe el valor del ASG indicado en `capacity.desired_size` por el indicado en esta propiedad. Puede valer cualquier número positivo, y -1 (por defecto), y en ese caso el valor original no es alterado.
  * **time**: (requerido) objeto con opciones relacionadas co nlas fechas y la recurrencia de la acción programada. 
    * **start_time_utc**: (opcional) string con la fecha de inicio de la acción, en formato UTC RFC 3339, siguiendo la sintaxis: `YYYY-MM-DDThh:mm:ssZ` (Ej: 2021-06-01T00:00:00Z). Si no se da valor a `recurrence_cron_expr` (indicando que la acción no es recurrente sino que ocurre una sola vez) es necesario indicar una hora de inicio.
    * **end_time_utc**: (opcional) string con la fecha de inicio de la acción, en formato UTC RFC 3339, siguiendo la sintaxis: `YYYY-MM-DDThh:mm:ssZ` (Ej: 2021-06-01T00:00:00Z). Si se da valor a `start_time_utc`, esta fecha debe ser posterior a la de inicio.
    * **recurrence_cron_expr**: (opcional) string en el formato de expresiones de Cron, que expresa la recurrencia de la acción programada. Si no se le da valor, la acción tiene lugar una sola vez.
    * **recurrence_expr_time_zone**: (opcional) se recomienda introducir la zona horaria en que se encuentra el usuario (Ej: `Europe/Paris`).
* **force_delete**: (opcional) valor booleano con que, si vale `true`, se permite la eliminación del ASG sin esperar a que sus instancias sean retiradas. Por defecto vale `false`.
* **suspended_processes**: (opcional) array de strings donde pueden indicarse acciones que normalmente realizan los Autoscaling Groups, y se desea que éste no ejecute. Los valores permitidos son:
  * `Launch`
  * `Terminate`
  * `HealthCheck`
  * `ReplaceUnhealthy`
  * `AZRebalance`
  * `AlarmNotification`
  * `ScheduledActions`
  * `AddToLoadBalancer`
  * `InstanceRefresh`
* **enabled_metrics**: (opcional) array de strings con métricas que se desea que estén habilitadas en este ASG. Este módulo no comprueba la valodez de los valores introducidos en este parámetro.
* **tags**: (opcional) map de strings donde se indican etiquetas adicionales para el ASG.

### Variables para Launch Templates

La variable donde se especifica la configuración de Launch Templates es `launch_template_config`. Algunas de las características para la creación de instancias, como las subredes donde son lanzadas, se indican en `auto_scaling_config`. De momento algunas características como las Caacity Reservations no están soportadas. Tener en cuenta que, por cómo funciona el provider y la API de AWS, cada vez que se aplica el código Terraform, se crea una nueva versión de los Launch Templates declarados, aunque no se hayan realizado cambios. Esta variable es un map de objetos donde las claves serán el nombre de los recursos creados, con las siguientes cláusulas:

* **template_description**: (opcional) string con una descripción para el LT.
* **ami**: (requerida) string con el ID de la AMI que se quiere utilizar para levantar instancias.
* **instance_type**: (requerida) string con el tipo de instancia que se desea crear. Este módulo no comprueba la validez de los datos introducidos.
* **iam_instance_profile**: (opcional) objeto con opciones para la asignación de un perfil IAM a las instancias creadas a partir de este LT. Se facilitan dos maneras de indicar el perfil, y no se puede dar valor a ambas propiedades del objeto simultáneamente.
  * **name**: (opcional) nombre del perfil IAM que utilizar.
  * **arn**: (opcional) ARN del perfil IAM a utilizar.
* **hostname_type**: (opcional) el tipo de hostname asignado a las instancias levnatadas a partir del LT. Puede tener uno de los siguientes valores:
  * `ip-name` (por defecto)
  * `resource-name`
* **networking**: (opcional) objeto con configuraciones a nivel de redes para las instancias.
  * **assign_public_ip_address**: (opcional) valor booleano con que se asigna automáticamente una dirección IP pública a las instancias. Por defecto vale `false`.
  * **security_groups**: (opcional) map de objetos donde se indican los Grupos de Seguridad que deben ser utilizados para el filtrado del tráfico de red desde y hacia las instancias. Cada objeto tiene las siguientes propiedades:
    * **id**: (requerida) el ID del Grupo de Seguridad.
* **key_pair_options**: (opcional) objeto donde indicar una clave SSH que utilizar para el inicio de sesión en las instancias.
  * **existing**: (opcional) objeto que, si se le da valor, se utilizará para hacer referencia a una clave SSH preexistente. No puede tener valor al mismo tiempo que `new`.
    * **key_name**: (requerida) nombre de la calve SSH preexistente a utilizar.
  * **new**: (opcional)  objeto que, si se le da valor, se utilizará para hacer referencia a una clave SSH declarada en `launch_template_new_ssh_key_config`, y que será creada al aplicar el código Terraform. No puede tener valor al mismo tiempo que `new`.
    * **key_name**: (requerida) nombre de la calve SSH nueva a utilizar. Debe ser un nombre declarado en `launch_template_new_ssh_key_config`.
* **storage**: (opcional) objeto con opciones relacionadas a la gestión del almacenamiento de las instancias. Tener en cuenta que las caracteristicas del volumen primario son especificadas por la AMI seleccionada, en este objeto solamente se pueden declarar volúmenes adicionales.
  * **ebs_optimized**: (opcional) indica si las instancias gozan de un aumento en la prioridad de su tráfico I/O de almacenamiento con respecto a otras instancias en el sistema AWS.
  * **additional_ebs_volumes**: (opcional) array de objetos donde cada uno representa un volumen EBS adicional que conectar a las instancias. Las propiedades de cada objeto son:
    * **device_name**: (requerida) nombre del dispositivo al ser conectado. La sintaxis depende del sistema operativo de la AMI y cada valor debe ser único para un mismo array.
    * **virtual_name**: (opcional) nombre virtual del dispositivo, por ejemplo `ephemeral0`. Proporcionar este valor, cuya validez no se comprueba, hace que el volumen pase a ser de tipo Instance Store, y por tanto impide que se puedan realizar otras configuraciones al volumen, como la encriptación, el Snapshot, etc. Cada valor debe ser único para un mismo array.
    * **snapshot_id**: (opcional) ID del snapshot a partir del que crear el volumen.
    * **delete_on_termination**: (opcional) valor booleano que indica si el volumen debe ser eliminado al eliminar la instancia que lo utiliza. Por defecto vale `true`.
    * **volume_options**: (opcional) objeto con opciones específicas sobre el volumen:
      * **size**: (opcional) capacidad del volumen en GB. Por defecto vale 8.
      * **type**: (opcional) tipo del volumen. Los valores permitidos son:
        * `standard` (por defecto)
        * `gp2`
        * `gp3`
        * `io1`
        * `io2`
        * `sc1`
        * `st1`
      * **iops**: (opcional) el valor para los IOPS. Solo puede tener valor cuando `type = io1 | type = io2 | type = gp3`, y debe ser un número tal que el ratio `iops / size` no supere 50.
    * **encryption**: (opcional) objeto con que se configura la encriptación del volumen:
      * **encrypted**: (opcional) valor booleano con que se indica si el volumen es encriptado. Por defecto vale `false`.
      * **kms_key_id**: (opcional) ID de la clave de KMS a utilizar para el encriptado. Solamente puede tener valor si `encrypted = true`, aunque no es necesaria en tal caso.
* **cpu_options**: (opcional) objeto con configuraciones relativas a la CPU de las instancias.
  * **core_count**: (opcional) cantidad de cores que tendrá la CPU.
  * **threads_per_core**: (opcional) cantidad de Threads que cada core puede gestionar. Si vale 1, el Hyperthreading está deshabilitado.
* **metadata_service**: (opcional) objeto con configuración sobre el Instance Metadata Service (IMDS).
  * **enabled**: (opcional) valor booleano con que se habilita o deshabilita IMDS para las instancias creadas a partir del Launch Template. Por defecto vale `true`.
  * **require_tokens**: (opcional) valor booleano con que se indica si, para obtener información de IMDS, primero es necesario obtener un token. Con este valor se controla si la versión de IMDS activa es la 2 (recomendado, con el valor `true`, por defecto) o la 1 (valor `false`).
  * **access_tags**_ (opcional) valor booleano con que se indica si es posible acceder a las etiquetas desde IMDS. Por defecto vale `true`.
* **state_options**: (opcional) objeto con configuraciones relacionadas con la operación de las instancias.
  * **stop_protection**: (opcional) valor booleano con que se habilita o deshabilita la protección para la detención de la instancia. Por defecto vale `false`.
  * **termination_protection**: (opcional) valor booleano con que se habilita o deshabilita la protección para la eliminación de la instancia. Por defecto vale `false`.
  * **shutdown_behavior**: (opcional) string con que se indica la acción que se realiza cuando la instancia es detenida. Los valores permitidos son:
    * `stop` 
    * `terminate` (por defecto, requerido cuando el Launch Template o un Autoscaling Group asociado utilizan las propiedades de instancias de tipo Spot)
  * **support_hibernation**: (opcional) valor booleano con que se habilita o deshabilita la hibernación. Depende del tipo de instancia escogido, y este módulo no comprueba si es válido habilitarlo según el tipo. Por defecto vale `false`.
  * **automatic_recovery**: (opcional) el valor a introducir en cuanto a la recuperación automática, que al deender del tipo de instancia escogido, este módulo no comprueba su validez. Valores de uso habitual son:
    * `default`
    * `enabled`
    * `disabled`
  * **detailed_monitoring**: (opcional) valor booleano con que se habilita o deshabilita el aumento en la granularidad del monitorado de las instancias. Por defecto vale `false`.
* **market_options**: (opcional) objeto con opciones relacionadas con el market e instancias de tipo Spot.
  * **market_type**: (opcional) string con que se indica el tipo de mercado. Puede o bien no tener valor (por defecto) o valer `spot`.
  * **spot_options**: (opcional) objeto con opciones relacionadas con instancias de tipo Spot. Solamente puede tener valor cuando `market_type = spot`.
    * **max_price**: (opcional) el precio máximo que el usuario está dispuesto a pagar por tener instancias en servicio. 
    * **request_type**: (opcional) string donde se indica la clase de solicitud Spot que se realiza. Puede tener los siguientes valores:
      * `persistent` (requiere que `state_options.shutdown_behavior` NO valga `terminate`)
      * `one-time` (por defecto, requiere que `state_options.shutdown_behavior` valga `terminate`)
    * **instance_interruption_behavior**: (opcional) string que define el comportamiento de AWS a la hora de interrumpir una instancia de tipo Spot. Puede tener los valores:
      * `terminate` (por defecto)
      * `stop`
      * `hibernate`
* **user_data**: (opcional) string con un script o comandos que quieran ser ejecutados al lanzar las instancias. Puede ser una string, una string multilínea, o texto codificado en Base64.
* **tags**: (opcional) map de strings donde se indican etiquetas que añadir a la Launch Template.
* **instance_tags**: (opcional) map de strings donde se indican etiquetas que añadir a las instancias creadas por el Launch Template.

### Variables para Claves SSH de Launch Templates

La variable donde se especifica la configuración de las claves SSH a ser creadas por este módulo y utilizadas por Launch Templates es `launch_template_new_ssh_key_config`. Esta variable es un map de objetos donde las claves serán el nombre de los recursos creados, con las siguientes cláusulas:

* **public_key**: (requerida) string con la clave pública SSH.
* **algorithm**: (opcional) el algoritmo usado durante la generación de la clave SSH. Es uuna propiedad simplemente utilizada para la creación de una etiqueta en el recurso desplegado, y no se comprueba la validez del valor introducido.
* **tags**: (opcional) map de strings con etiquetas adicionales para las claves.


## Valores de Salida

Los valores de salida del módulo son los siguientes:

* [launch_templates](#launch_templates)
* [launch_template_ssh_keys](#launch_template_ssh_keys)
* [auto_scaling_groups](#auto_scaling_groups)
* [auto_scaling_common_lifecycle_hooks](#auto_scaling_common_lifecycle_hooks)
* [auto_scaling_common_lifecycle_hooks_per_asg](#auto_scaling_common_lifecycle_hooks_per_asg)
* [auto_scaling_notifications_per_asg](#auto_scaling_notifications_per_asg)
* [auto_scaling_schedule](#auto_scaling_schedule)
* [auto_scaling_schedules_per_asg](#auto_scaling_schedules_per_asg)
* [auto_scaling_policies_simple_scaling](#auto_scaling_policies_simple_scaling)
* [auto_scaling_policies_simple_scaling_per_asg](#auto_scaling_policies_simple_scaling_per_asg)
* [auto_scaling_policies_step_scaling](#auto_scaling_policies_step_scaling)
* [auto_scaling_policies_step_scaling_per_asg](#auto_scaling_policies_step_scaling_per_asg)
* [auto_scaling_policies_target_tracking_scaling](#auto_scaling_policies_target_tracking_scaling)
* [auto_scaling_policies_target_tracking_scaling_per_asg](#auto_scaling_policies_target_tracking_scaling_per_asg)
* [auto_scaling_policies](#auto_scaling_policies)
* [auto_scaling_policies_per_asg_classified](#auto_scaling_policies_per_asg_classified)
* [auto_scaling_policies_per_asg](#auto_scaling_policies_per_asg)
* [auto_scaling_policies_predictive_scaling](#auto_scaling_policies_predictive_scaling)
* [auto_scaling_policies_predictive_scaling_per_asg](#auto_scaling_policies_predictive_scaling_per_asg)
* [target_groups](#target_groups)
* [target_groups_linked_to_nlb](#target_groups_linked_to_nlb)
* [target_groups_linked_to_alb](#target_groups_linked_to_alb)
* [target_groups_per_lb](#target_groups_per_lb)
* [target_groups_linked_to_nlb_per_lb](#target_groups_linked_to_nlb_per_lb)
* [target_groups_linked_to_alb_per_lb](#target_groups_linked_to_alb_per_lb)
* [target_groups_instance_attachment](#target_groups_instance_attachment)
* [target_groups_instance_attachment_per_tg](#target_groups_instance_attachment_per_tg)
* [target_groups_asg_attachment](#target_groups_asg_attachment)
* [target_groups_asg_attachment_per_tg](#target_groups_asg_attachment_per_tg)
* [load_balancers](#load_balancers)
* [application_load_balancers](#application_load_balancers)
* [network_load_balancers](#network_load_balancers)(#load_balancer_public_ip_addresses_per_lb)
* [load_balancer_listeners](#load_balancer_listeners)
* [load_balancer_listeners_per_lb](#load_balancer_listeners_per_lb)
* [application_load_balancer_listeners](#application_load_balancer_listeners)
* [application_load_balancer_listeners_per_lb](#application_load_balancer_listeners_per_lb)
* [network_load_balancer_listeners](#network_load_balancer_listeners)
* [network_load_balancer_listeners_per_lb](#network_load_balancer_listeners_per_lb)
* [application_load_balancer_listener_additional_rules](#application_load_balancer_listener_additional_rules)
* [application_load_balancer_listener_additional_rules_per_listener](#application_load_balancer_listener_additional_rules_per_listener)
* [load_balancer_dns_record](#load_balancer_dns_record)

### launch_templates

Se trata de un map donde las claves son los nombres de las Launch Templates creadas, y los valores son objetos que mezclan la información devuelta por el recurso pertinente, así como propiedades añadidos por el módulo donde se referencian otros aspectos complementarios, que se definen a continuación:

* **ssh_key**: apunta al objeto que reptesenta la clave SSH asociada al LT, solo en caso de haber utilizado una de nueva creación. Si se utiliza una preexistente, vale null.

```plaintext

launch_templates  = {
  lt-fastapi = {
    block_device_mappings = []
    cpu_options = [
      {
        core_count = null
        threads_per_core = null
      },
    ]
    disable_api_stop = false
    disable_api_termination = false
    ebs_optimized = "false"
    iam_instance_profile = [
      {
        arn  = "..."
        name = "..."
      },
    ]
    instance_initiated_shutdown_behavior = "stop"
    instance_market_options = [
      {
        market_type  = null
        spot_options = [
          {
            max_price = null
          },
        ]
      },
    ]
    instance_type = "..."
    key_name = "..."
    maintenance_options = [
      {
        auto_recovery = null
      },
    ]
    monitoring = [
      {
        enabled = false
      },
    ]
    name = "lt-1"
    network_interfaces = [
      {
        associate_public_ip_address = "true"
        security_groups = [...]
      },
    ]
    private_dns_name_options = [
      {
        enable_resource_name_dns_a_record = true
        hostname_type = "ip-name"
      },
    ]
    tag_specifications = [
      {
        resource_type = "instance"
        tags = {
          ami = "..."
          detailed_monitoring = "false"
          ebs_optimized = "false"
          instance_type = "..."
          launch_template_name = "lt-1"
          security_group_names = "sec_group_1,sec_group_2"
          shutdown_behavior = "stop"
          ssh_key_is_new = "true"
          ssh_key_name = "..."
          stop_protection = "false"
          support_hibernation = "false"
          termination_protection = "false"
        }
      },
    ]
    tags = {...}
    update_default_version = true
    user_data = null
  }
}

```

### launch_template_ssh_keys

Se trata de un map donde las claves son los nombres de las claves SSH creadas para ser utilizadas por Launch Templates, y los valores son objetos con la información devuelta por el recurso pertinente.

```plaintext
launch_template_ssh_keys = {
  key_pair_1 = {
    fingerprint = "..."
    id = "..."
    key_name = "key_pair_1"
    public_key = "..."
    region = "..."
    tags  = {...}
  }
}
```

### auto_scaling_groups

Un map donde las claves son los nombres de los Autoscaling Groups creados, y los valores son objetos que mezclan la información devuelta por el recurso pertinente, así como propiedades añadidos por el módulo donde se referencian otros aspectos complementarios:

* **scaling_policies**: map con las políticas de autoescalado organizadas por nombre, que apuntan a los objetos que las representan de `auto_scaling_policies_per_asg`.
* **scaling_policies_predictive**: map con las políticas de autoescalado predictivas organizadas por nombre, que apuntan a los objetos que las representan de `auto_scaling_policies_predictive_scaling_per_asg`.
* **common_lifecycle_hooks**: map con los Lifecycle Hooks asociados a este ASG, organizados por su nombre tal como se indica en la variable de entrada `lifecycle_hook_config`, que apuntan a los objetos presentados en `auto_scaling_common_lifecycle_hooks`.
* **notification**: si se han configurado notificaciones para este ASG, esta propiedad presenta el mismo objeto que `auto_scaling_notifications_per_asg`, para este ASG concreto. Si no se ha configurado vale null.
* **schedules**: map con las acciones programadas declaradas para este ASG, que no estén pasados de fecha, organizados por su nombre tal como se indica en la variable de entrada `schedule`, que apuntan a los objetos presentados en `auto_scaling_schedules_per_asg` para este ASG concreto.

```plaintext
auto_scaling_groups = {
  asg1 = {
    availability_zone_distribution = [
      {
        capacity_distribution_strategy = "balanced-best-effort"
      },
    ]
    common_lifecycle_hooks = {
      hook1 = {
        autoscaling_group_name = "asg1"
        default_result = "ABANDON"
        heartbeat_timeout = 2000
        lifecycle_transition = "autoscaling:EC2_INSTANCE_LAUNCHING"
        name = "hook1"
        notification_metadata = null
        notification_target_arn = null
      }
    }
    default_cooldown = 60
    default_instance_warmup = 30
    desired_capacity_type = "units"
    enabled_metrics = null
    force_delete = false
    force_delete_warm_pool = false
    health_check_grace_period = 300
    health_check_type = "EC2"
    initial_lifecycle_hook = []
    instance_lifecycle_policy = (known after apply)
    instance_maintenance_policy = [
      {
        max_healthy_percentage = 150
        min_healthy_percentage = 50
      },
    ]
    instance_refresh = [
      {
        preferences = [
          {
            alarm_specification = []
            auto_rollback = false
            checkpoint_delay = "3000"
            checkpoint_percentages = []
            instance_warmup = null
            max_healthy_percentage = 100
            min_healthy_percentage = 90
            scale_in_protected_instances = "Ignore"
            skip_matching = false
            standby_instances = "Ignore"
          },
        ]
        strategy = "Rolling"
        triggers = [
          "launch_template",
        ]
      },
    ]
    launch_configuration = null
    launch_template = [
      {
        name = "lt-1"
        version = "$Latest"
      },
    ]
    max_instance_lifetime = 0
    max_size = 3
    metrics_granularity = "1Minute"
    min_elb_capacity = null
    min_size = 1
    name = "asg1"
    notification = null
    protect_from_scale_in = false
    scaling_policies = {
      pol1 = {
        adjustment_type = "ChangeInCapacity"
        autoscaling_group_name = "asg1"
        cloudwatch_alarm = {
          actions_enabled = true
          alarm_name = "asg1_pol1_alarm"
          comparison_operator = "GreaterThanOrEqualToThreshold"
          evaluation_periods = 2
          insufficient_data_actions = null
          metric_name = null
          metric_query = [
            {
              expression = ""
              id = "m1"
              label = ""
              metric = [
                {
                  dimensions = {
                    AutoScalingGroupName = "asg1"
                  }
                  metric_name = "CPUUtilization"
                  namespace = "AWS/EC2"
                  period = 300
                  stat = "Average"
                  unit = ""
                },
              ]
              period      = null
              return_data = true
            },
          ]
          namespace = null
          ok_actions = null
          tags = {
            Name = "asg1_pol1_alarm"
            auto_scaling_group_name = "asg1"
            policy_complete_name = "asg1_pol1"
            policy_name = "pol1"
          }
          threshold = 50
          treat_missing_data = "missing"
        }
        cooldown = 60
        enabled = true
        estimated_instance_warmup = null
        name = "pol1"
        policy_complete_name = "asg1_pol1"
        policy_name = "pol1"
        policy_type = "SimpleScaling"
        scaling_adjustment = 2
        step_adjustment = []
        target_tracking_configuration = []
      }
    }
    scaling_policies_predictive = {}
    schedules = {
      sched1 = {
        autoscaling_group_name = "asg1"
        desired_capacity = 1
        start_time = "..."
        end_time = "..."
        max_size = 2
        min_size = 1
        recurrence = null
        scheduled_action_name = "sched1"
      }
    }
    termination_policies = [
      "Default",
    ]
    timeouts = null
    wait_for_capacity_timeout = "10m"
  }
}
```

### auto_scaling_common_lifecycle_hooks

Map con todos los Lifecycle Hooks declarados para todos los ASGs, donde las claves sno la concatenación del nombre del ASG y el del Hook: `<nombre_asg>_<nombre_hook>`. Apuntan al objeto devuelto por el recurso `aws_autoscaling_lifecycle_hook`.

```plaintext
auto_scaling_common_lifecycle_hooks = {
  asg1_hook1 = {
    autoscaling_group_name = "asg1"
    default_result = "ABANDON"
    heartbeat_timeout = 2000
    lifecycle_hook_name = "hook1"
    lifecycle_transition = "autoscaling:EC2_INSTANCE_LAUNCHING"
    name = "hook1"
    notification_metadata = null
  }
}
```

### auto_scaling_common_lifecycle_hooks_per_asg

Map donde aparecen los nombres de cada ASG, que apuntan a un map con los nombres de los Hooks asociados a cada ASG, y éstos apuntan al objeto devuelto por el recurso `aws_autoscaling_lifecycle_hook`.

```plaintext
auto_scaling_common_lifecycle_hooks_per_asg = {
  asg1 = {
    hook1 = {
      autoscaling_group_name  = "asg1"
      default_result = "ABANDON"
      heartbeat_timeout = 2000
      lifecycle_transition = "autoscaling:EC2_INSTANCE_LAUNCHING"
      name = "hook1"
    }
  }
}
```

### auto_scaling_notifications_per_asg

Map donde aparecen los nombres de cada ASG, que apuntan al objeto devuelto por el recurso `aws_autoscaling_notification`.

```plaintext
auto_scaling_notifications_per_asg = {
  asg1 = {
    group_names = [
      "asg1",
    ]
    notifications = [
      "autoscaling:EC2_INSTANCE_LAUNCH",
    ]
    topic_arn = "..."
  }
}
```

### auto_scaling_schedule

Map con todas las acciones planificadas que no estén fuera de fecha, declaradas para todos los ASGs, donde las claves sno la concatenación del nombre del ASG y el del Schedule: `<nombre_asg>_<nombre_schedule>`. Apuntan al objeto devuelto por el recurso `auto_scaling_schedules`.

```plaintext
auto_scaling_schedule = {
  asg1_sched1 = {
    auto_scaling_group_name = "asg1"
    autoscaling_group_name = "asg1"
    desired_capacity = 1
    start_time = "..."
    end_time = "..."
    max_size = 2
    min_size = 1
    recurrence = null
    schedule_name = "sched1"
    scheduled_action_name = "sched1"
  }
  + asg1_sched2 = {
    auto_scaling_group_name = "asg1"
    autoscaling_group_name = "asg1"
    desired_capacity = 1
    start_time = "..."
    end_time = "..."
    max_size = 2
    min_size = 1
    recurrence = "*/2 * * * *"
    schedule_name = "sched2"
    scheduled_action_name = "sched2"
  }
}
```

### auto_scaling_schedules_per_asg

Map donde aparecen los nombres de cada ASG, que apuntan a un map con los nombres de las acciones planificadas asociadas a cada ASG, y éstas apuntan al objeto devuelto por el recurso `auto_scaling_schedules`.

```plaintext
auto_scaling_schedules_per_asg = {
  asg1 = {
    sched1 = {
      auto_scaling_group_name = "asg1"
      autoscaling_group_name = "asg1"
      desired_capacity = 1
      start_time = "..."
      end_time = "..."
      max_size = 2
      min_size = 1
      recurrence = null
      schedule_name = "sched1"
      scheduled_action_name = "sched1"
    }
  }
}
```

### auto_scaling_policies_simple_scaling

Map con todas las políticas de autoescalado simples declaradas para todos los ASGs, donde las claves son la concatenación del nombre del ASG y el de la política: `<nombre_asg>_<nombre_politica>`. Apuntan a objetos que mezclan las propiedades del devuelto por el recurso `aws_autoscaling_policy`, y otras añadidas:

* **cloudwatch_alarm**: el objeto que representa a la alarma de Cloudwatch creada para la política.

* **policy_name**: el nombre simple de la política, sin incluir el del ASG.

```plaintext
auto_scaling_policies_simple_scaling = {
  asg1_pol1 = {
    adjustment_type = "ChangeInCapacity"
    autoscaling_group_name = "asg1"
    cloudwatch_alarm = {
      actions_enabled = true
      alarm_name = "asg1_pol1_alarm"
      comparison_operator = "GreaterThanOrEqualToThreshold"
      evaluation_periods = 2
      insufficient_data_actions = null
      metric_query = [
        {
          account_id = ""
          expression = ""
          id = "m1"
          label = ""
          metric = [
          {
            dimensions  = {
              AutoScalingGroupName = "asg1"
            }
            metric_name = "CPUUtilization"
            namespace   = "AWS/EC2"
            period      = 300
            stat        = "Average"
            unit        = ""
            },
          ]
          period      = null
          return_data = true
        },
      ]
      ok_actions = null
      threshold = 10
      treat_missing_data = "missing"
      unit = null
      tags = {
        Name = "asg1_pol1_alarm"
        auto_scaling_group_name = "asg1"
        policy_complete_name = "asg1_pol1"
        policy_name = "pol1"
      }
    }
    cooldown = 60
    enabled = true
    estimated_instance_warmup = null
    name = "pol1"
    policy_complete_name = "asg1_pol1"
    policy_name = "pol1"
    policy_type = "SimpleScaling"
    scaling_adjustment = 2
  }
}
```

### auto_scaling_policies_simple_scaling_per_asg

Map donde aparecen los nombres de cada ASG, que apuntan a un map con los nombres de las políticas de autoescalado simples asociadas a cada ASG, y éstas apuntan al mismo tipo de objeto comentado en `auto_scaling_policies_simple_scaling`.

```plaintext
auto_scaling_policies_simple_scaling_per_asg = {
  asg1 = {
    pol1 = {
      adjustment_type = "ChangeInCapacity"
      autoscaling_group_name = "asg1"
      cloudwatch_alarm = {
        actions_enabled = true
        alarm_name = "asg1_pol1_alarm"
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods = 2
        insufficient_data_actions = null
        metric_query = [
          {
            account_id = ""
            expression = ""
            id = "m1"
            label = ""
            metric = [
            {
              dimensions  = {
                AutoScalingGroupName = "asg1"
              }
              metric_name = "CPUUtilization"
              namespace   = "AWS/EC2"
              period      = 300
              stat        = "Average"
              unit        = ""
              },
            ]
            period      = null
            return_data = true
          },
        ]
        ok_actions = null
        threshold = 10
        treat_missing_data = "missing"
        unit = null
        tags = {
          Name = "asg1_pol1_alarm"
          auto_scaling_group_name = "asg1"
          policy_complete_name = "asg1_pol1"
          policy_name = "pol1"
        }
      }
      cooldown = 60
      enabled = true
      estimated_instance_warmup = null
      name = "pol1"
      policy_complete_name = "asg1_pol1"
      policy_name = "pol1"
      policy_type = "SimpleScaling"
      scaling_adjustment = 2
    }
  }
}
```

### auto_scaling_policies_step_scaling

Map con todas las políticas de autoescalado por pasos declaradas para todos los ASGs, donde las claves son la concatenación del nombre del ASG y el de la política: `<nombre_asg>_<nombre_politica>`. Apuntan a objetos que mezclan las propiedades del devuelto por el recurso `aws_autoscaling_policy`, y otras añadidas:

* **cloudwatch_alarm**: el objeto que representa a la alarma de Cloudwatch creada para la política.

* **policy_name**: el nombre simple de la política, sin incluir el del ASG.

```plaintext
auto_scaling_policies_step_scaling = {
  asg1_pol1 = {
    adjustment_type = "ChangeInCapacity"
    autoscaling_group_name = "asg1"
    cloudwatch_alarm = {
      actions_enabled = true
      alarm_description = null
      alarm_name = "asg1_pol1_alarm"
      comparison_operator = "GreaterThanOrEqualToThreshold"
      evaluation_periods = 2
      insufficient_data_actions = null
      metric_query = [
        {
          expression = ""
          id = "m1"
          label = ""
          metric = [
            {
              dimensions  = {
                AutoScalingGroupName = "asg1"
              }
              metric_name = "CPUUtilization"
              namespace  = "AWS/EC2"
              period      = 300
              stat = "Average"
              unit = ""
            },
          ]
          period = null
          return_data = true
        },
      ]
      ok_actions = null
      statistic = null
      tags = {
        Name = "asg1_pol1_alarm"
        auto_scaling_group_name = "asg1"
        policy_complete_name = "asg1_pol1"
        policy_name = "pol1"
      }
      threshold = 10
      threshold_metric_id = null
      treat_missing_data = "missing"
      unit = null
    }
    cooldown = null
    enabled = true
    name = "pol1"
    policy_complete_name = "asg1_pol1"
    policy_name = "pol1"
    policy_type = "StepScaling"
    step_adjustment = [
      {
        metric_interval_lower_bound = "0"
        metric_interval_upper_bound = "10"
        scaling_adjustment = 1
      },
      {
        metric_interval_lower_bound = "10"
        metric_interval_upper_bound = ""
        scaling_adjustment = 2s
      },
    ]
  }
}
```

### auto_scaling_policies_step_scaling_per_asg

Map donde aparecen los nombres de cada ASG, que apuntan a un map con los nombres de las políticas de autoescalado por pasos asociadas a cada ASG, y éstas apuntan al mismo tipo de objeto comentado en `auto_scaling_policies_step_scaling`.

```plaintext
auto_scaling_policies_step_scaling_per_asg = {
  asg1 = {
    pol1 = {
      adjustment_type = "ChangeInCapacity"
      autoscaling_group_name = "asg1"
      cloudwatch_alarm = {
        actions_enabled = true
        alarm_description = null
        alarm_name = "asg1_pol1_alarm"
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods = 2
        insufficient_data_actions = null
        metric_query = [
          {
            expression = ""
            id = "m1"
            label = ""
            metric = [
              {
                dimensions  = {
                  AutoScalingGroupName = "asg1"
                }
                metric_name = "CPUUtilization"
                namespace  = "AWS/EC2"
                period      = 300
                stat = "Average"
                unit = ""
              },
            ]
            period = null
            return_data = true
          },
        ]
        ok_actions = null
        statistic = null
        tags = {
          Name = "asg1_pol1_alarm"
          auto_scaling_group_name = "asg1"
          policy_complete_name = "asg1_pol1"
          policy_name = "pol1"
        }
        threshold = 10
        threshold_metric_id = null
        treat_missing_data = "missing"
        unit = null
      }
      cooldown = null
      enabled = true
      name = "pol1"
      policy_complete_name = "asg1_pol1"
      policy_name = "pol1"
      policy_type = "StepScaling"
      step_adjustment = [
        {
          metric_interval_lower_bound = "0"
          metric_interval_upper_bound = "10"
          scaling_adjustment = 1
        },
        {
          metric_interval_lower_bound = "10"
          metric_interval_upper_bound = ""
          scaling_adjustment = 2s
        },
      ]
    }
  }
}
```

### auto_scaling_policies_target_tracking_scaling

Map con todas las políticas de autoescalado de tipo Target Tracking declaradas para todos los ASGs, donde las claves son la concatenación del nombre del ASG y el de la política: `<nombre_asg>_<nombre_politica>`. Apuntan a objetos que mezclan las propiedades del devuelto por el recurso `aws_autoscaling_policy`, y otras añadidas:

* **policy_name**: el nombre simple de la política, sin incluir el del ASG.

```plaintext
auto_scaling_policies_target_tracking_scaling = {
  asg1_pol1 = {
    autoscaling_group_name = "asg1"
    cooldown = null
    enabled = true
    min_adjustment_magnitude = null
    name = "pol1"
    policy_complete_name = "asg1_pol1"
    policy_name = "pol1"
    policy_type = "TargetTrackingScaling"
    target_tracking_configuration = [
      {
        customized_metric_specification = [
          {
            metric_dimension = []
            metrics = [
              {
                expression = ""
                id = "m1"
                label = ""
                metric_stat = [
                  {
                    metric = [
                      {
                        dimensions = [
                          {
                            name = "AutoScalingGroupName"
                            value = "asg1"
                          },
                        ]
                        metric_name = "CPUUtilization"
                        namespace = "AWS/EC2"
                      },
                    ]
                    period = 60
                    stat = "Average"
                    unit = ""
                  },
                ]
                return_data = true
              },
            ]
            namespace = null
            period = null
            statistic = null
            unit = null
          },
        ]
        disable_scale_in = false
        predefined_metric_specification = []
        target_value = 50
      },
    ]
  }
}
```

### auto_scaling_policies_target_tracking_scaling_per_asg

Map donde aparecen los nombres de cada ASG, que apuntan a un map con los nombres de las políticas de autoescalado  de tipo Target Tracking asociadas a cada ASG, y éstas apuntan al mismo tipo de objeto comentado en `auto_scaling_policies_target_tracking_scaling`.

```plaintext
auto_scaling_policies_target_tracking_scaling_per_asg = {
  asg1 = {
    pol1 = {
      autoscaling_group_name = "asg1"
      cooldown = null
      enabled = true
      min_adjustment_magnitude = null
      name = "pol1"
      policy_complete_name = "asg1_pol1"
      policy_name = "pol1"
      policy_type = "TargetTrackingScaling"
      target_tracking_configuration = [
        {
          customized_metric_specification = [
            {
              metric_dimension = []
              metrics = [
                {
                  expression = ""
                  id = "m1"
                  label = ""
                  metric_stat = [
                    {
                      metric = [
                        {
                          dimensions = [
                            {
                              name = "AutoScalingGroupName"
                              value = "asg1"
                            },
                          ]
                          metric_name = "CPUUtilization"
                          namespace = "AWS/EC2"
                        },
                      ]
                      period = 60
                      stat = "Average"
                      unit = ""
                    },
                  ]
                  return_data = true
                },
              ]
              namespace = null
              period = null
              statistic = null
              unit = null
            },
          ]
          disable_scale_in = false
          predefined_metric_specification = []
          target_value = 50
        },
      ]
    }
  }
}
```

### auto_scaling_policies

Map con todas las políticas de autoescalado declaradas para todos los ASGs, donde las claves son la concatenación del nombre del ASG y el de la política: `<nombre_asg>_<nombre_politica>`. Apuntan a objetos que mezclan las propiedades del devuelto por el recurso `aws_autoscaling_policy`, y otras añadidas, que dependen del tipo de política, detallados en `auto_scaling_policies_simple_scaling`, `auto_scaling_policies_step_scaling` y `auto_scaling_policies_target_tracking_scaling`.

### auto_scaling_policies_per_asg_classified

Map donde aparecen los nombres de cada ASG, que apuntan a un objeto con las siguientes características:

* **simple_scaling**: un map con las políticas de autoescalado simple asociadas a este ASG.
* **step_scaling**: un map con las políticas de autoescalado por pasos asociadas a este ASG.
* **target_tracking_scaling**: un map con las políticas de autoescalado de tipo Target Tracking asociadas a este ASG.

```plaintext
auto_scaling_policies_per_asg_classified = {
  asg1 = {
    simple_scaling = {
      pol1_simple = {...}
    }
    step_scaling = {
      pol1_step = {...}
    }
    target_tracking_scaling = {
      pol1_target_tracking = {...}
    }
  }
}
```

### auto_scaling_policies_per_asg

Map donde aparecen los nombres de cada ASG, que apuntan a un map con todas las políticas de autoescalado asociadas a cada uno.

```plaintext
auto_scaling_policies_per_asg = {
  asg1 = {
    pol1_simple = {...}
    pol1_step = {...}
    pol1_target_tracking = {...}
  }
}
```

### auto_scaling_policies_predictive_scaling

Map con todas las políticas de autoescalado predictivas declaradas para todos los ASGs, donde las claves son la concatenación del nombre del ASG y el de la política: `<nombre_asg>_<nombre_politica>`. Apuntan a objetos que mezclan las propiedades del devuelto por el recurso `aws_autoscaling_policy`, y otras añadidas:

* **policy_name**: el nombre simple de la política, sin incluir el del ASG.

```plaintext
auto_scaling_policies_predictive_scaling = {
  asg1_pred1 = {
    autoscaling_group_name = "asg1"
    cooldown = null
    enabled = true
    name = "pred1"
    policy_compolete_name = "asg1_pred1"
    policy_name = "pred1"
    policy_type = "PredictiveScaling"
    predictive_scaling_configuration = [
      {
        max_capacity_breach_behavior = "HonorMaxCapacity"
        metric_specification = [
          {
            customized_capacity_metric_specification = []
            customized_load_metric_specification = [
              {
                metric_data_queries = [
                  {
                    expression  = null
                    id = "m1"
                    label = null
                    metric_stat = [
                      {
                        metric = [
                          {
                            dimensions  = [
                              {
                                name = "AutoScalingGroupName"
                                value = "asg1"
                              },
                            ]
                            metric_name = "CPUUtilization"
                            namespace = "AWS/EC2"
                          },
                        ]
                        stat = "Average"
                        unit = null
                      },
                    ]
                    return_data = true
                  },
                ]
              },
            ]
            customized_scaling_metric_specification  = [
              {
                metric_data_queries = [
                  {
                    expression = null
                    id = "m1"
                    label = null
                    metric_stat = [
                      {
                        metric = [
                          {
                            dimensions  = [
                              {
                                name = "AutoScalingGroupName"
                                value = "asg1"
                              },
                            ]
                            metric_name = "CPUUtilization"
                            namespace = "AWS/EC2"
                          },
                        ]
                        stat = "Average"
                        unit = null
                      },
                    ]
                    return_data = true
                  },
                ]
              },
            ]
            predefined_load_metric_specification = []
            predefined_metric_pair_specification = []
            predefined_scaling_metric_specification = []
            target_value = 10
          },
        ]
        mode = "ForecastAndScale"
        scheduling_buffer_time = null
      },
    ]
  }
}
```

### auto_scaling_policies_predictive_scaling_per_asg

Map donde aparecen los nombres de cada ASG, que apuntan a un map con los nombres de las políticas de autoescalado predictivas asociadas a cada ASG, y éstas apuntan al mismo tipo de objeto comentado en `auto_scaling_policies_predictive_scaling`.

```plaintext
auto_scaling_policies_predictive_scaling_per_asg = {
  asg1 = {
    pred1 = {
      autoscaling_group_name = "asg1"
      cooldown = null
      enabled = true
      name = "pred1"
      policy_compolete_name = "asg1_pred1"
      policy_name = "pred1"
      policy_type = "PredictiveScaling"
      predictive_scaling_configuration = [
        {
          max_capacity_breach_behavior = "HonorMaxCapacity"
          metric_specification = [
            {
              customized_capacity_metric_specification = []
              customized_load_metric_specification = [
                {
                  metric_data_queries = [
                    {
                      expression  = null
                      id = "m1"
                      label = null
                      metric_stat = [
                        {
                          metric = [
                            {
                              dimensions  = [
                                {
                                  name = "AutoScalingGroupName"
                                  value = "asg1"
                                },
                              ]
                              metric_name = "CPUUtilization"
                              namespace = "AWS/EC2"
                            },
                          ]
                          stat = "Average"
                          unit = null
                        },
                      ]
                      return_data = true
                    },
                  ]
                },
              ]
              customized_scaling_metric_specification  = [
                {
                  metric_data_queries = [
                    {
                      expression = null
                      id = "m1"
                      label = null
                      metric_stat = [
                        {
                          metric = [
                            {
                              dimensions  = [
                                {
                                  name = "AutoScalingGroupName"
                                  value = "asg1"
                                },
                              ]
                              metric_name = "CPUUtilization"
                              namespace = "AWS/EC2"
                            },
                          ]
                          stat = "Average"
                          unit = null
                        },
                      ]
                      return_data = true
                    },
                  ]
                },
              ]
              predefined_load_metric_specification = []
              predefined_metric_pair_specification = []
              predefined_scaling_metric_specification = []
              target_value = 10
            },
          ]
          mode = "ForecastAndScale"
          scheduling_buffer_time = null
        },
      ]
    }
  }
}
```

### target_groups

Map donde aparecen los nombres de todos los Target Groups declarados en el módulo, y apuntan a un objeto que mezcla las propiedades obtenidas por el recurso `aws_lb_target_group`, así como otras añadidas por el módulo:

* **auto_scaling_groups_attached**: map con los nombres de los ASGs vinvulados a este Target Group, que apuntan a un objeto que mezcla el comentado en `auto_scaling_groups`, y añade la propiedad `attachment`, donde aparece el objeto de vinculación del TG y el ASG.

* **instance_attachment**: map con los nombres de las instancias vinculadas a este ASG, que apuntan al objeto de la vinculación.

```plaintext
target_groups = {
  tg1-alb = {
    auto_scaling_groups_attached = {
      asg1 = {...}
    }
    deregistration_delay = "300"
    health_check = [
      {
        enabled = true
        healthy_threshold = 2
        interval = 5
        matcher = "200"
        path = "/"
        port = "traffic-port"
        protocol = "HTTP"
        timeout = 4
        unhealthy_threshold = 2
      },
    ]
    instance_attachment = {}
    load_balancing_algorithm_type = "round_robin"
    name = "tg1-alb"
    port = 8000
    protocol = "HTTP"
    slow_start = 30
    stickiness = [
      {
        cookie_duration = 86400
        cookie_name = null
        enabled = true
        type            = "lb_cookie"
      },
    ]
    tags = {...}
    target_control_port = null
    target_failover = (known after apply)
    target_group_health = [
      {
        dns_failover = [
            {
              minimum_healthy_targets_count = "1"
              minimum_healthy_targets_percentage = "off"
            },
          ]
        unhealthy_state_routing = []
      },
    ]
    target_type = "instance"
  }
}
```

### target_groups_linked_to_nlb

Map donde aparecen los nombres de los Target Groups vinculados a un Network Load Balancer, que apuntan a un objeto con la misma estructura que el comentado en el output `target_groups`.

### target_groups_linked_to_alb

Map donde aparecen los nombres de los Target Groups vinculados a un Application Load Balancer, que apuntan a un objeto con la misma estructura que el comentado en el output `target_groups`.

### target_groups_per_lb

Map donde las claves son los nombres de todos los Load Balancers, y apuntan a un map con los nombres de aquellos Target Groups que tengan enlazados a través de Listeners con accinoes de tipo Forward. Los objetos que representan a cada Target Group son los mismos comentados en el output `target_groups`.

```plaintext
target_groups_per_lb = {
  lb2-alb = {
    tg1-alb = {
      auto_scaling_groups_attached = {
        asg1 = {...}
      }
      deregistration_delay = "300"
      health_check = [
        {
          enabled = true
          healthy_threshold = 2
          interval = 5
          matcher = "200"
          path = "/"
          port = "traffic-port"
          protocol = "HTTP"
          timeout = 4
          unhealthy_threshold = 2
        },
      ]
      instance_attachment = {}
      load_balancing_algorithm_type = "round_robin"
      name = "tg1-alb"
      port = 8000
      protocol = "HTTP"
      slow_start = 30
      stickiness = [
        {
          cookie_duration = 86400
          cookie_name = null
          enabled = true
          type            = "lb_cookie"
        },
      ]
      tags = {...}
      target_control_port = null
      target_failover = (known after apply)
      target_group_health = [
        {
          dns_failover = [
              {
                minimum_healthy_targets_count = "1"
                minimum_healthy_targets_percentage = "off"
              },
            ]
          unhealthy_state_routing = []
        },
      ]
      target_type = "instance"
    }
  }
}
```

### target_groups_linked_to_nlb_per_lb

Map donde las claves son los nombres solamente de los Network Load Balancers, y apuntan a un map con los nombres de aquellos Target Groups que tengan enlazados a través de Listeners con accinoes de tipo Forward. Los objetos que representan a cada Target Group son los mismos comentados en el output `target_groups`.

### target_groups_linked_to_alb_per_lb

Map donde las claves son los nombres solamente de los Application Load Balancers, y apuntan a un map con los nombres de aquellos Target Groups que tengan enlazados a través de Listeners con accinoes de tipo Forward. Los objetos que representan a cada Target Group son los mismos comentados en el output `target_groups`.

### target_groups_instance_attachment

Map con todos los objetos de asociación de instancias a Target Groups, donde las claves son la concatenación del nombre del Target Group y el de la instancia: `<nombre_tg>_<nombre_instancia>`. Apuntan a los objetos devueltos por el recurso `aws_lb_target_group_attachment`.

```plaintext
target_groups_instance_attachment = {
  tg1-alb_instance-1 = {
    instance_name = "instance-1"
    port = 8000
    target_group_name = "tg1-alb"
  }
}
```

### target_groups_instance_attachment_per_tg

Map donde aparecen los nombres de cada Target Group, que apuntan a un map con los nombres de las instancias que tienen vinculadas, y éstas apuntan al objeto devuelto por el recurso `aws_lb_target_group_attachment`.

```plaintext
target_groups_instance_attachment_per_tg = {
  tg1-alb = {
    instance-1 = {
      instance_name = "instance-1"
      port = 8000
      target_group_name = "tg1-alb"
    }
  }
}
```

### target_groups_asg_attachment

Map con todos los objetos de asociación de Autoscaling Groups a Target Groups, donde las claves son la concatenación del nombre del Target Group y el del ASG: `<nombre_tg>_<nombre_asg>`. Apuntan a los objetos devueltos por el recurso `aws_autoscaling_traffic_source_attachment`. 

```plaintext
target_groups_asg_attachment = {
  
}
```

### target_groups_asg_attachment_per_tg

Map donde aparecen los nombres de cada Target Group, que apuntan a un map con los nombres de los ASGs que tienen vinculadas, y éstos apuntan al objeto devuelto por el recurso `aws_autoscaling_traffic_source_attachment`.

```plaintext
target_groups_asg_attachment_per_tg = {
  tg1-alb = {
    asg1 = {...}
  }
}
```

### load_balancers

Map donde aparecen todos los Load Balancers declarados. Apuntan a un objeto que mezcla el devuelto por el recurso `aws_lb` y propiedades añadidas por el módulo:

* **listeners**: map con los nombres de los listeners creados para este LB, organizados por nombre simple, y apuntan a los mismos objetos que el valor de salida `load_balancer_listeners_per_lb`.

* **dns_record**: el objeto devuelto por el recurso `aws_route53_record` en caso de que se haya querido crear un record DNS para el LB. En caso contrario vale null.

* **public_ip_addresses**: solo en caso de Network Load Balancers, contiene un map con los nombres de cada subred en que el LB tiene presencia, y apuntan al objeto `aws_eip` con la IP publica asociada al LB para dicha subred.

```plaintext
load_balancers = {
  lb1-nlb = {
    access_logs = [
      {
        bucket = ""
        enabled = false
        prefix = ""
      },
    ]
    connection_logs = [
      {
        bucket = ""
        enabled = false
        prefix = ""
      },
    ]
    dns_record = {
      alias = []
      name = "lb1-nlb"
      ttl = 432
      type = "CNAME"
    }
    dns_record_client_routing_policy = "any_availability_zone"
    enable_deletion_protection = false
    enforce_security_group_inbound_rules_on_private_link_traffic = "on"
    health_check_logs = []
    internal = false
    listeners = {
      list1 = {
        alpn_policy = null
        certificate_arn = "..."
        default_action = [
          {
            authenticate_oidc = []
            fixed_response = []
            forward = [
              {
                stickiness = [
                  {
                    duration = 3600
                    enabled = false
                  },
                ]
                target_group = [
                  {
                    weight = 1
                  },
                ]
              },
            ]
            jwt_validation = []
            order = 1
            redirect = []
            target_group_arn = null
            type = "forward"
          },
        ]
        port = 80
        protocol = "TLS"
        ssl_policy = "ELBSecurityPolicy-2016-08"
        tags = {
          listener_complete_name = "lb1-nlb_list1"
          listener_name = "list1"
          load_balancer_name = "lb1-nlb"
          load_balancer_type = "network"
          port = "80"
          protocol = "TLS"
        }
      }
    }
    load_balancer_type = "network"
    name = "lb1-nlb"
    public_ip_addresses = {
      "subn_public_10.11.0.0/24_0" = {
        address = {...}
        allocation_id = {...}
        domain = "vpc"
        load_balancer_name = "lb1-nlb"
        load_balancer_subnet_name = "subn_public_10.11.0.0/24_0"
        tags = {...}
      }
    }
    subnet_mapping = [
      {
        subnet_id = "..."
      },
    ]
    tags = {...}
  }
  lb2-alb = {
    access_logs = [
      {
        bucket = ""
        enabled = false
        prefix = null
      },
    ]
    connection_logs = [
      {
        bucket = ""
        enabled = false
        prefix = null
      },
    ]
    dns_record = null
    drop_invalid_header_fields = true
    enable_http2 = true
    enable_xff_client_port = false
    health_check_logs = [
      {
        bucket = ""
        enabled = false
        prefix = null
      },
    ]
    internal = false
    listeners = {
      list1 = {
        additional_rules = false
        certificate_arn = "..."
        default_rule = [
          {
            authenticate_cognito = []
            authenticate_oidc = []
            fixed_response = []
            forward = [
              {
                stickiness = [
                  {
                    duration = 360
                    enabled = true
                  },
                ]
                target_group = [
                  {
                    arn = "..."
                    weight = 1
                  },
                ]
              },
            ]
            jwt_validation = []
            order = 1
            redirect = []
            target_group_arn = null
            type = "forward"
          },
        ]
        port = 443
        protocol = "HTTPS"
        routing_http_response_server_enabled = true
        routing_http_response_strict_transport_security_header_value = "max-age=31536000; includeSubDomains; preload"
        ssl_policy = "ELBSecurityPolicy-2016-08"
        tags = {
          listener_complete_name = "lb2-alb_list1"
          listener_name = "list1"
          load_balancer_name = "lb2-alb"
          load_balancer_type = "application"
          port = "443"
          protocol = "HTTPS"
        }
      }
    }
    load_balancer_type = "application"
    name = "lb2-alb"
    preserve_host_header = false
    subnet_mapping = [
      {
        subnet_id = "..."
      },
      {
        subnet_id = "..."
      },
      {
        subnet_id = "..."
      },
    ]
    tags = {...}
    xff_header_processing_mode = "append"
  }
}
```

### application_load_balancers

Map donde aparecen los Application Load Balancers declarados. Apuntan al mismo objeto detallado en el output `load_balancers`.

### network_load_balancers

Map donde aparecen los Network Load Balancers declarados. Apuntan al mismo objeto detallado en el output `load_balancers`.

### load_balancer_listeners

Map con todos los Listeners, donde las claves son la concatenación del nombre del Load Balancer y el del Listener: `<nombre_lb>_<nombre_listener>`. Apuntan a los objetos devueltos por el recurso `aws_lb_listener`, con propiedades añadidas por el módulo:

* **default_rule**: objeto que representa la regla por defecto, un array de objetos donde cada uno es una de las acciones de la regla.

* **additional_rules**: map donnde las claves son los nombres simples de las reglas adicionales asociadas a este Listener, que apuntan al objeto devuelto por `aws_lb_listener_rule`.

```plaintext
load_balancer_listeners = {
  lb1-nlb_list1 = {
    alpn_policy = null
    certificate_arn = "..."
    default_rule = [
      {
        authenticate_oidc = []
        fixed_response = []
        forward = [
          {
            stickiness = [
              {
                duration = 3600
                enabled = false
              },
            ]
            target_group = [
              {
                arn = "..."
                weight = 1
              },
            ]
          },
        ]
        jwt_validation = []
        order = 1
        redirect = []
        type = "forward"
      },
    ]
    port = 80
    protocol = "TLS"
    ssl_policy = "ELBSecurityPolicy-2016-08"
    tags = {
      listener_complete_name = "lb1-nlb_list1"
      listener_name = "list1"
      load_balancer_name = "lb1-nlb"
      load_balancer_type = "network"
      port = "80"
      protocol = "TLS"
    }
  }
  lb2-alb_list1 = {
    additional_rules = {
      rule2 = {
        action = [
          {
            authenticate_cognito = []
            authenticate_oidc = []
            fixed_response = [
              {
                content_type = "text/plain"
                message_body = "..."
                status_code = "200"
              },
            ]
            forward = []
            jwt_validation = []
            order = 1
            redirect = []
            target_group_arn = null
            type = "fixed-response"
          },
        ]
        condition = [
          {
            host_header = []
            http_header = []
            http_request_method = []
            path_pattern = []
            query_string = []
            source_ip = [
              {
                values = [
                  "1.1.1.0/24",
                ]
              },
            ]
          },
        ]
        priority     = "..."
        tags = {
          listener_complete_name = "lb2-alb_list1"
          listener_name = "list1"
          load_balancer_name = "lb2-alb"
          load_balancer_type = "application"
          rule_complete_name = "lb2-alb_list1_rule2"
          rule_name = "rule2"
        }
        transform = []
      }
    }
    alpn_policy = null
    certificate_arn = "..."
    default_rule = [
      {
        authenticate_cognito = []
        authenticate_oidc = []
        fixed_response = []
        forward = [
          {
            stickiness = [
              {
                duration = 360
                enabled = true
              },
            ]
            target_group = [
              {
                arn = "..."
                weight = 1
              },
            ]
          },
        ]
        jwt_validation = []
        order = 1
        redirect = []
        target_group_arn = null
        type = "forward"
      },
    ]
    port = 443
    protocol = "HTTPS"
    routing_http_response_server_enabled = true
    routing_http_response_strict_transport_security_header_value = "max-age=31536000; includeSubDomains; preload"
    ssl_policy = "ELBSecurityPolicy-2016-08"
    tags = {
      listener_complete_name = "lb2-alb_list1"
      listener_name = "list1"
      load_balancer_name = "lb2-alb"
      load_balancer_type = "application"
      port = "443"
      protocol = "HTTPS"
    }
  }
}
```

### load_balancer_listeners_per_lb

Map donde aparecen los nombres de cada Load Balancer, que apuntan a un map con los nombres de los Listeners que tienen vinculados, y éstos apuntan al tipo de objeto comentado en `load_balancer_listeners`.

```plaintext
load_balancer_listeners_per_lb = {
  lb1-bln = {
    list1 = {
      alpn_policy = null
      certificate_arn = "..."
      default_rule = [
        {
          authenticate_oidc = []
          fixed_response = []
          forward = [
            {
              stickiness = [
                {
                  duration = 3600
                  enabled = false
                },
              ]
              target_group = [
                {
                  arn = "..."
                  weight = 1
                },
              ]
            },
          ]
          jwt_validation = []
          order = 1
          redirect = []
          type = "forward"
        },
      ]
      port = 80
      protocol = "TLS"
      ssl_policy = "ELBSecurityPolicy-2016-08"
      tags = {
        listener_complete_name = "lb1-nlb_list1"
        listener_name = "list1"
        load_balancer_name = "lb1-nlb"
        load_balancer_type = "network"
        port = "80"
        protocol = "TLS"
      }
    }
  }
  lb2-alb = {
    list1 = {
      additional_rules = true
      alpn_policy = null
      certificate_arn = "..."
      default_rule = [
        {
          authenticate_cognito = []
          authenticate_oidc = []
          fixed_response = []
          forward = [
            {
              stickiness = [
                {
                  duration = 360
                  enabled = true
                },
              ]
              target_group = [
                {
                  arn = "..."
                  weight = 1
                },
              ]
            },
          ]
          jwt_validation = []
          order = 1
          redirect = []
          target_group_arn = null
          type = "forward"
        },
      ]
      port = 443
      protocol = "HTTPS"
      routing_http_response_server_enabled = true
      routing_http_response_strict_transport_security_header_value = "max-age=31536000; includeSubDomains; preload"
      ssl_policy = "ELBSecurityPolicy-2016-08"
      tags = {
        listener_complete_name = "lb2-alb_list1"
        listener_name = "list1"
        load_balancer_name = "lb2-alb"
        load_balancer_type = "application"
        port = "443"
        protocol = "HTTPS"
      }
    }
  }
}
```

### application_load_balancer_listeners

Map con todos los Listeners asociados a un Application Load Balancer, donde las claves son la concatenación del nombre del Load Balancer y el del Listener: `<nombre_alb>_<nombre_listener>`. Apuntan a los objetos comentados en `load_balancer_listeners`.

### application_load_balancer_listeners_per_lb

Map donde aparecen los nombres de cada Application Load Balancer, que apuntan a un map con los nombres de los Listeners que tienen vinculados, y éstos apuntan al tipo de objeto comentado en `load_balancer_listeners`.

### network_load_balancer_listeners

Map con todos los Listeners asociados a un Network Load Balancer, donde las claves son la concatenación del nombre del Load Balancer y el del Listener: `<nombre_nlb>_<nombre_listener>`. Apuntan a los objetos comentados en `load_balancer_listeners`.

### network_load_balancer_listeners_per_lb

Map donde aparecen los nombres de cada Network Load Balancer, que apuntan a un map con los nombres de los Listeners que tienen vinculados, y éstos apuntan al tipo de objeto comentado en `load_balancer_listeners`.

### application_load_balancer_listener_additional_rules

Map donde aparecen las reglas adicionales para Listeners de Application Load Balancers (los NLBs, al no poder tener más de una regla por cada Listener, no soportan reglas adicionales), con las claves siendo una concatenación del nombre completo del Listener, y el de la regla: `<nombre_lb>_<nombre_listener>_<nombre_regla>`. Apuntan al objeto devuelto por el recurso `aws_lb_listener_rule` que las representa.

```plaintext
application_load_balancer_listener_additional_rules = {
  lb2-alb_list1_rule2 = {
    action = [
      {
        authenticate_cognito = []
        authenticate_oidc = []
        fixed_response = [
          {
            content_type = "text/plain"
            message_body = "..."
            status_code = "200"
          },
        ]
        forward = []
        jwt_validation = []
        order = 1
        redirect = []
        target_group_arn = null
        type = "fixed-response"
      },
    ]
    condition = [
      {
        host_header = []
        http_header = []
        http_request_method = []
        path_pattern = []
        query_string = []
        source_ip = [
          {
            values = [
              "1.1.1.0/24",
            ]
          },
        ]
      },
    ]
    priority     = "..."
    tags = {
      listener_complete_name = "lb2-alb_list1"
      listener_name = "list1"
      load_balancer_name = "lb2-alb"
      load_balancer_type = "application"
      rule_complete_name = "lb2-alb_list1_rule2"
      rule_name = "rule2"
    }
    transform = []
  }
}
```

### application_load_balancer_listener_additional_rules_per_listener

Map donde aparecen los nombres completos de Listeners asociados a Application Load Balancers (concatenación del nombre del LB y el del Listener), que apuntan a un map con los nombres simples de las reglas adicionales asociadas a cada uno, que apuntan al objeto devuelto por el recurso `aws_lb_listener_rule` que las representa.

```plaintext
application_load_balancer_listener_additional_rules_per_lb = {
  lb2-alb_list1 = {
    rule2 = {
      action = [
        {
          authenticate_cognito = []
          authenticate_oidc = []
          fixed_response = [
            {
              content_type = "text/plain"
              message_body = "..."
              status_code = "200"
            },
          ]
          forward = []
          jwt_validation = []
          order = 1
          redirect = []
          target_group_arn = null
          type = "fixed-response"
        },
      ]
      condition = [
        {
          host_header = []
          http_header = []
          http_request_method = []
          path_pattern = []
          query_string = []
          source_ip = [
            {
              values = [
                "1.1.1.0/24",
              ]
            },
          ]
        },
      ]
      priority     = "..."
      tags = {
        listener_complete_name = "lb2-alb_list1"
        listener_name = "list1"
        load_balancer_name = "lb2-alb"
        load_balancer_type = "application"
        rule_complete_name = "lb2-alb_list1_rule2"
        rule_name = "rule2"
      }
      transform = []
    }
  }
}
```

### load_balancer_dns_record

Map con los nombres de cada Load Balancer, que apuntan a un objeto devuelto por el recurso `aws_route53_record` que representa el record DNS creado para el mismo, en caso de que se haya habilitado.

```plaintext
load_balancer_dns_record = {
  lb1-nlb = {
    alias = []
    name = "lb1-nlb"
    ttl = 432
    type = "CNAME"
  }
  lb2-alb = {
    alias = [
      {
        evaluate_target_health = true
        name = "..."
        zone_id = "..."
      },
    ]
    name = "..."
    ttl = null
    type = "A"
  }
}
```


## Limitaciones

* [Comprobaciones que no se Realizan](#comprobaciones-que-no-se-realizan)
* [Warnings](#warnings)

### Comprobaciones que no se Realizan

Como se ha mencionado en otras partes de este archivo, hay algunas propiedades cuya validez el módulo no comprueba.

Las comprobaciones previas que realiza este módulo, en caso de fallar, lo hacen antes de que sea creado ningún recurso, lo que ayuda con el rollback, si aplicase, y permite la existencia de la variable `validate_only`.

Sin embargo, ante situaciones especializadas, o en casos de propiedades cuyos valores son sujetos a cambios con el tiempo, el provider de AWS para Terraform lanzará un error, pero probablemente sea tras haber creado algún recurso. Para evitar situaciones de este tipo en producción, se recomienda encarecidamente probar las funcionalidades de este módulo en entornos aislados antes de utilizarlos con infraestructura productiva.

Si se da una situación como esa, es posible aún así hacer un rollback únicamente de los recursos creados por este módulo, con los siguientes comandos:

```bash 
MODULE_NAME="modulo_network_service"
DESTROY_MODULE_PLAN_FILE_NAME="destroy-ec2-instance.plan"

terraform plan -destroy -target=module.${MODULE_NAME} -out=${DESTROY_MODULE_PLAN_FILE_NAME}

terraform apply ${DESTROY_MODULE_PLAN_FILE_NAME}
```

### Warnings

Al ejecutar `terraform plan` ó `terraform apply`, recibiremos algunas advertencias dependiendo de lo que estemos haciendo, como la siguiente:

```plaintext
│ Warning: 'launch_template' always triggers an instance refresh and can be removed
│ 
│   with module.vpc_main_network_service.aws_autoscaling_group.auto_scaling_groups["asg1"],
│   on --- line 5, in resource "aws_autoscaling_group" "auto_scaling_groups":
│    5: resource "aws_autoscaling_group" "auto_scaling_groups" {
```

Esto es debido a que este módulo permite interacciones entre los recursos entre los distintos recursos creados que pueden no estar recomendadas por AWS en todos los casos. Sin embargo al ser éste un módulo relativamente generalista, debe soportar multitud de posibilidades, incluso aquellas que puedan no ser beneficiosas en todos los casos.

Por tanto estas advertencias no son problemáticas, y para reducir el espacio ocupado por ellas, se puede usar el flag `-compact-warnings`, de la siguiente manera:

```bash
terraform plan -compact-warnings
terraform apply -compact-warnings
```






## Ejemplos de Uso

* [Launch Templates](#launch-templates)
* [Autoscaling Groups](#autoscaling-groups)
* [Target Groups](#target-groups)
* [Load Balancers](#load-balancers)

### Launch Templates

En el siguiente ejemplo se muestra el uso de gran parte de las funcionalidades que proporciona este módulo en cuanto a la creación de Launch Templates. Además se crea una nueva clave SSH a través de `launch_template_new_ssh_key_config`.

```hcl
module "demo" {
  source = ...

  launch_template_config = {
    lt1 = {
      ami = "ami-..."
      instance_type = "c5d.large"

      networking = {
        security_groups = {
          sec_group_1 = {
            id = "..."
          }
        }
      }

      key_pair_options = {
        new = {
          key_name = "ssh_key_1"
        }
      }

      storage = {
        additional_ebs_volumes = [
          # volumen sencillo
          {
            device_name = "/dev/sdc"
          },
          # volumen que personaliza opciones del volumen y configura IOPS
          {
            device_name = "/dev/sdd"
            volume_options = {
              size = 100
              type = "io2"
              iops = 3000
            }
          },
          # volumen que personaliza opciones de encriptado
          {
            device_name = "/dev/sde"
            encryption = {
              encrypted = true
            }
          },
          # volumen de tipo instance store
          {
            device_name = "/dev/sdf"
            virtual_name = "ephemeral0"
          }
        ]
      }

      state_options = {
        termination_protection = false
        detailed_monitoring = true
      }

      market_options = {
        market_type = "spot"
        spot_options = {
          max_price = "0.01"
        }
      }

      user_data = <<-EOF
        #!/bin/bash
        apt update
        apt install apache2 -y
      EOF

      tags = {
        added_lt_tag = "test"
      }

      instance_tags = {
        added_instance_tag = "test"
      }
    }
  }

  launch_template_new_ssh_key_config = {
    ssh_key_1 = {
      public_key = "ssh-rsa ..."
    }
  }
}
```

### Autoscaling Groups

En el siguiente ejemplo se muestra el uso de gran parte de las funcionalidades que proporciona este módulo en cuanto a la creación de Autoscaling Groups, incidiendo especialmente en el uso de políticas de autoescalado. Además se indica una configuración escueta para el Launch Template complementario. Se crean los siguientes ASGs:

* `asg_simple`: el más complejo, y que más configuraciones tiene aplicadas, cuenta con políticas de autoescalado simples (una para aumentar y otra para reducir la cantidad de instancias en base a la carga de CPU), así como una política de escalado predictiva que utiliza `load_spec` y `scaling_spec`, y demás configuraciones adicionales.
* `asg_step`: cuenta con políticas de autoescalado por pasos (una para aumentar y otra para reducir la cantidad de instancias en base a la carga de CPU).
* `asg_target_tracking`: cuenta con dos políticas de autoescalado de tipo Target Tracking, una de ellas utiliza métricas predefinidas para escalar en base a la carga de CPU de las instancias, y la otra utiliza una métrica personalizada para el mismo fin.
* `asg_fixed`: en este caso no utiliza autoescalado. Simplemente se indica una cantidad de instancias deseada de manera estática. Además se utiliza `mixed_instances`, indicando los tipos de instancia a utilizar de manera explícita.

```hcl
module "demo" {
  source = ...

  auto_scaling_config = {
    asg_simple = {
      capacity = {
        max_size = 3
        min_size = 1
      }

      policies = {
        auto_scaling_policies = {
          simple_up_cpu = {
            simple_scaling = {
              adjustment = {
                value = 1
              }
              cloudwatch_alarm = {
                comparison_operator = "GreaterThanThreshold"
                threshold = 50
                custom_metrics = [
                  {
                    id = "m1"
                    metric_stat = {
                      stat = "Average"
                      namespace = "AWS/EC2"
                      metric_name = "CPUUtilization"
                      dimensions = {
                        name = "AutoScalingGroupName"
                        value = "asg1"
                      }
                    }
                  }
                ]
              }
            }
          }

          simple_down_cpu = {
            simple_scaling = {
              adjustment = {
                value = -1
              }
              cloudwatch_alarm = {
                comparison_operator = "LessThanThreshold"
                threshold = 50
                custom_metrics = [
                  {
                    id = "m1"
                    metric_stat = {
                      stat = "Average"
                      namespace = "AWS/EC2"
                      metric_name = "CPUUtilization"
                      dimensions = {
                        name = "AutoScalingGroupName"
                        value = "asg1"
                      }
                    }
                  }
                ]
              }
            }
          }
        }

        predictive_policies = {
          pred_cpu = {
            metric_config = {
              target_value = 50

              load_spec = {
                custom_data_queries = [
                  {
                    id = "m1"

                    metric_stat = {
                      stat = "Sum"
                      namespace = "AWS/EC2"
                      metric_name = "CPUUtilization"
                      dimensions = {
                        name = "AutoScalingGroupName"
                        value = "asg1"
                      }
                    }
                  }
                ]
              }

              scaling_spec = {
                custom_data_queries = [
                  {
                    id = "m1"

                    metric_stat = {
                      stat = "Average"
                      namespace = "AWS/EC2"
                      metric_name = "CPUUtilization"
                      dimensions = {
                        name = "AutoScalingGroupName"
                        value = "asg1"
                      }
                    }
                  }
                ]
              }
            }
          }
        }
      }

      scaling = {
        instance_maintenance_policy = {
          min_healthy_percentage = 50
          max_healthy_percentage = 150
        }
      }

      placement = {
        subnets = {
          subn1 = {
            id = "..."
          }
        }
      }

      instance_config = {
        launch_template = {
          name = "lt1"
          version_behavior = "always_instance_refresh"
        }

        launch_template = {
          name = "lt1"
        }

        improved_metrics_granularity = true

        health_check_config = {
          grace_period = 60
        }
      }

      lifecycle_hook_config = {
        hook_launch = {
          lifecycle_transition = "autoscaling:EC2_INSTANCE_LAUNCHING"
          initial_hook = false
          timeout_seconds = 300
        }
      }

      notifications = {
        events = [
          "autoscaling:EC2_INSTANCE_LAUNCH_ERROR",
          "autoscaling:EC2_INSTANCE_TERMINATE_ERROR"
        ]
        topic_arn = "..."
      }

      schedule = {
        sched_no_recurrence = {
          capacity = {
            min_size = 1
            max_size = 2
            desired_size = 1
          }

          time = {
            start_time_utc = "2026-08-27T17:28:00Z"
            end_time_utc = "2026-08-27T17:29:00Z"
          }
        }
        sched_recurrence = {
          capacity = {
            min_size = 1
            max_size = 2
            desired_size = 2
          }

          time = {
            recurrence_cron_expr = "* * * * *"
            recurrence_expr_time_zone = "Europe/Madrid"
          }
        }
      }
    }

    asg_step = {
      capacity = {
        max_size = 3
        min_size = 1
      }

      policies = {
        auto_scaling_policies = {
          step_up_cpu = {
            step_scaling = {
              adjustment = {
                steps = [
                  {
                    value = 2
                    lower_bound = 10
                  },
                  {
                    value = 1
                    upper_bound = 10
                    lower_bound = 0
                  }
                ]
              }
              cloudwatch_alarm = {
                comparison_operator = "GreaterThanThreshold"
                threshold = 50
                custom_metrics = [
                  {
                    id = "m1"
                    metric_stat = {
                      stat = "Average"
                      namespace = "AWS/EC2"
                      metric_name = "CPUUtilization"
                      dimensions = {
                        name = "AutoScalingGroupName"
                        value = "asg1"
                      }
                    }
                  }
                ]
              }
            }
          }

          step_down_cpu = {
            step_scaling = {
              adjustment = {
                steps = [
                  {
                    value = -2
                    upper_bound = -10
                  },
                  {
                    value = -1
                    lower_bound = -10
                    upper_bound = 0
                  }
                ]
              }
              cloudwatch_alarm = {
                comparison_operator = "LessThanThreshold"
                threshold = 50
                custom_metrics = [
                  {
                    id = "m1"
                    metric_stat = {
                      stat = "Average"
                      namespace = "AWS/EC2"
                      metric_name = "CPUUtilization"
                      dimensions = {
                        name = "AutoScalingGroupName"
                        value = "asg1"
                      }
                    }
                  }
                ]
              }
            }
          }
        }
      }

      scaling = {
        instance_maintenance_policy = {
          min_healthy_percentage = 50
          max_healthy_percentage = 150
        }
      }

      placement = {
        subnets = {
          subn1 = {
            id = "..."
          }
        }
      }

      instance_config = {
        launch_template = {
          name = "lt1"
        }
      }
    }

    asg_target_tracking = {
      capacity = {
        max_size = 3
        min_size = 1
      }

      policies = {
        auto_scaling_policies = {
          target_tracking_predefined_cpu = {
            target_tracking_scaling = {
              target_value = 50

              predefined_metric = {
                type = "ASGAverageCPUUtilization"
              }
            }
          }

          target_tracking_custom_cpu = {
            target_tracking_scaling = {
              target_value = 50

              custom_metrics = [
                {
                  id = "m1"
                  metric_stat = {
                    stat = "Average"
                    namespace = "AWS/EC2"
                    metric_name = "CPUUtilization"
                    dimensions = {
                      name = "AutoScalingGroupName"
                      value = "asg1"
                    }
                  }
                }
              ]
            }
          }
        }
      }

      scaling = {
        instance_maintenance_policy = {
          min_healthy_percentage = 50
          max_healthy_percentage = 150
        }
      }

      placement = {
        subnets = {
          subn1 = {
            id = "..."
          }
        }
      }

      instance_config = {
        launch_template = {
          name = "lt1"
        }
      }
    }

    asg_fixed = {
      capacity = {
        max_size = 3
        min_size = 1
        desired_units = 2
      }

      placement = {
        subnets = {
          subn1 = {
            id = "..."
          }
        }
      }

      instance_config = {
        launch_template = {
          name = "lt1"
        }
      }
    }
  }

  launch_template_config = {
    lt1 = {
      ami = "ami-..."
      instance_type = "c5d.large"

      networking = {
        security_groups = {
          sec_group_1 = {
            id = "..."
          }
        }
      }

      key_pair_options = {
        existing = {
          key_name = "..."
        }
      }
    }
  }
}
```

Un ejemplo más, en este caso se indican dos ASGs, donde se ahonda en el uso de `mixed_instances`:

* `asg_types`: ASG que no utiliza autoescalado. Se utiliza `mixed_instances`, indicando los tipos de instancia a utilizar de manera explícita. Además se configura la distribución para contar con cierta base de instancias bajo demanda, y que el resto de instancias bajo demanda levantadas lo hagan en modo prioritario, que es recomendado cuando se indican tipos de instancias de manera explícita.
* `asg_requirements`: ASG que no utiliza autoescalado. Se utiliza `mixed_instances`, indicando los tipos de instancia a utilizar a través de condiciones. Además se configura la distribución para contar con cierta base de instancias bajo demanda, y que todo el resto de instancias creadas sean de tipo Spot (algo poco recomendable), y se aprovecha para mostrar la posible configuración cuando `spot_added_capacity.allocation_strategy = lowest-price`.

```hcl
module "demo" {
  source = ...

  auto_scaling_config = {
    asg_types = {
      capacity = {
        max_size = 10
        min_size = 1
        desired_units = 8
      }

      placement = {
        subnets = {
          subn1 = {
            id = "..."
          }
        }
      }

      instance_config = {
        launch_template = {
          name = "lt1"
        }

        mixed_instances = {
          specification = {
            types = [
              {
                type = "t3.small"
                weighted_capacity = 2
              },
              {
                type = "t3.medium"
                weighted_capacity = 3
              },
            ]
          }

          distribution = {
            on_demand_base_capacity = 2

            on_demand_added_capacity = {
              percentage = 50
              allocation_strategy = "prioritized"
            }
          }
        }
      }
    }

    asg_requirements = {
      capacity = {
        max_size = 10
        min_size = 1
        desired_units = 8
      }

      placement = {
        subnets = {
          subn1 = {
            id = "..."
          }
        }
      }

      instance_config = {
        launch_template = {
          name = "lt1"
        }

        mixed_instances = {
          specification = {
            requirements = {
              cpu = {
                count = {
                  min = 2
                  max = 16
                }
                manufacturers = ["amd"]
              }

              memory = {
                size_mib = {
                  min = 4096
                }
              }

              accelerator = {
                count = {
                  min = 1
                  max = 1
                }

                types = ["gpu"]
              }

              instance_generations = ["current"]

              instance_types = {
                excluded = [
                  "c7d.*"
                ]
              }

              local_storage = {
                spec = "required"

                types = "ssd"
              }

              spot_max_price = {
                percentage_of_on_demand_optimal_price = 50
              }

              on_demand_max_price = {
                percentage_over_lowest_price = 30
              }
            }
          }

          distribution = {
            on_demand_base_capacity = 2

            on_demand_added_capacity = {
              percentage = 0
            }

            spot_added_capacity = {
              allocation_strategy = "lowest-price"
              instance_pools = 15
            }
          }
        }
      }
    }
  }

  launch_template_config = {
    lt1 = {
      ami = "ami-..."
      instance_type = "c5d.large"

      networking = {
        security_groups = {
          sec_group_1 = {
            id = "..."
          }
        }
      }

      key_pair_options = {
        existing = {
          key_name = "..."
        }
      }
    }
  }
}
```

### Target Groups

En el siguiente ejemplo se muestra el uso de gran parte de las funcionalidades que proporciona este módulo en cuanto a la creación de Target Groups. Además se indica una configuración escueta para los Load Balancers, el ASG y el Launch Template complementarios. Se crean los siguientes Target Groups:

* `tg_nlb`: un Target Group vinculado a un Network Load Balancer, indicándose propiedades exclusivas para recursos de este tipo.
* `tg_alb`: un Target Group vinculado a un Application Load Balancer, indicándose propiedades exclusivas para recursos de este tipo.

```hcl
module "demo" {
  source = ...

  target_group_config = {
    tg_nlb = {
      target_config = {
        protocol = "TCP"
        instance_port = 8000

        health_check = {
          protocol = "TCP"
          healthy_threshold = 4
          unhealthy_threshold = 3
          interval = 15
          timeout = 14

          target_health_state = {
            unhealthy_draining_interval = 150
          }
        }

        attachment = {
          autoscaling_groups = [
            "asg1"
          ]
        }
      }

      load_balancing_config = {
        dns_failover = {
          minimum_healthy_targets_percentage = "80"
        }

        stickiness = {
          enabled = true
          type = "source_ip"
        }
      }

      tags = {
        additional_tag = "test"
      }
    }

    tg_alb = {
      target_config = {
        protocol = "HTTP"
        instance_port = 80

        health_check = {
          protocol = "HTTP"
          path = "/health"
          healthy_threshold = 3
          unhealthy_threshold = 2
          interval = 30
          timeout = 20
        }

        attachment = {
          autoscaling_groups = [
            "asg1"
          ]
        }
      }

      load_balancing_config = {
        load_balancing_algorithm_type = "weighted_random"
        load_balancing_anomaly_mitigation = "on"

        stickiness = {
          enabled = true
          type = "lb_cookie"
          cookie_duration = 72000
        }
      }

      tags = {
        additional_tag = "test"
      }
    }
  }

  load_balancing_config = {
    lb_alb = {
      listeners = {
        tg_alb = {
          port = 80
          protocol = "HTTP"

          rules = {
            forward_tg_alb = {
              actions = [
                {
                  forward = {
                    target_groups = [
                      {
                        name = "tg_alb"
                      }
                    ]
                  }
                }
              ]
            }
          }
        }
      }

      security_config = {
        security_groups = {
          sg1 = {
            id = "..."
          }
        }
      }

      network_config = {
        subnets = {
          subn1 = {
            id = "..."
            availability_zone = "..."
            vpc_id = "..."
          }
          subn2 = {
            id = "..."
            availability_zone = "..."
            vpc_id = "..."
          }
        }
      }

      application_lb_config = {}
    }
    lb_nlb = {
      listeners = {
        tg_nlb = {
          port = 8000
          protocol = "TCP"

          rules = {
            forward_tg_nlb = {
              actions = [
                {
                  forward = {
                    target_groups = [
                      {
                        name = "tg_nlb"
                      }
                    ]
                  }
                }
              ]
            }
          }
        }
      }

      security_config = {
        security_groups = {
          sg1 = {
            id = "..."
          }
        }
      }

      network_config = {
        subnets = {
          subn1 = {
            id = "..."
            availability_zone = "..."
            vpc_id = "..."
          }
        }
      }

      network_lb_config = {}
    }
  }

  auto_scaling_config = {
    asg1 = {
      capacity = {
        max_size = 3
        min_size = 1
        desired_units = 2
      }

      placement = {
        subnets = {
          subn1 = {
            id = "..."
          }
        }
      }

      instance_config = {
        launch_template = {
          name = "lt1"
        }
      }
    }
  }

  launch_template_config = {
    lt1 = {
      ami = "ami-..."
      instance_type = "c5d.large"

      networking = {
        security_groups = {
          sec_group_1 = {
            id = "..."
          }
        }
      }

      key_pair_options = {
        existing = {
          key_name = "..."
        }
      }
    }
  }
}
```

### Load Balancers

En el siguiente ejemplo se muestra el uso de gran parte de las funcionalidades que proporciona este módulo en cuanto a la creación de Load Balancers. Además se indica una configuración escueta para los Target Groups, el ASG y el Launch Template complementarios. Se crean los siguientes recursos:

* `lb_alb`: un Application Load Balancer que utiliza propiedades exclusivas para recursos de este tipo. Cuenta con dos Listeners:
  * `https`: un Listener con una sola regla, que utiliza varias acciones, en una de ellas se muestra un ejemplo de configuración de acciones de tipo `authenticate-oidc`, y en la siguiente se realiza un `forward` al Target Group `tg_alb`. Además se configura adecuadamente para utilizar HTTPS.
  * `http`: un Listener con dos reglas. En `redirector`, que no es por defecto, se utiliza una acción de tipo `redirect` y se reescribe el nombre del header Host, en caso de que la IP de origen esté dentro de `1.1.1.0/24`. La acción por defecto, llamada `default`, envía a los clientes el contenido HTML obtenido de un arachivo local.
* `lb_nlb`: un Network Load Balancer que utiliza propiedades exclusivas para recursos de este tipo. Cuenta con un Listener de tipo `forward`, donde se configura TLS.

```hcl
module "demo" {
  source = ...

  load_balancing_config = {
    lb_alb = {
      listeners = {
        https = {
          port = 443
          protocol = "HTTPS"

          tls_options = {
            certificate = {
              existing = {
                arn = "..."
              }
            }
          }

          routing_http_response = {
            strict_transport_security_header_value = "max-age=6000; includeSubDomains; preload"
            access_control = {
              allow_methods = "GET,POST"
              expose_headers = "Content-Language,Content-Length,Content-Type"
            }
          }

          rules = {
            main = {
              actions = [
                {
                  authenticate_oidc = {
                    authorization_endpoint = "https://oidc-provider.com/authorize"
                    issuer = "https://oidc-provider.com/"
                    token_endpoint = "https://oidc-provider.com/token"
                    user_info_endpoint = "https://oidc-provider.com/userinfo"
                    client_id = "..."
                    client_secret = "..."
                  }
                },
                {
                  forward = {
                    target_groups = [
                      {
                        name = "tg_alb"
                      }
                    ]
                  }
                }
              ]
            }
          }
        }

        http = {
          port = 80
          protocol = "HTTP"

          rules = {
            default = {
              actions = [
                {
                  fixed_response = {
                    content_type = "text/html"
                    message_body = {
                      local_file = {
                        relative_path = "file.html"
                      }
                    }
                  }
                }
              ]
            }

            redirector = {
              priority = 1
              is_default = false

              actions = [
                {
                  redirect = {
                    host = "example.com"
                    path = "/"
                    protocol = "HTTPS"
                    port = "443"
                  }
                }
              ]

              conditions = {
                source_ip = [
                  "1.1.1.0/24"
                ]
              }

              transform = {
                host_header_rewrite = {
                  regex = "lb_alb.mydomain.com"
                  replace = "example.com"
                }
              }
            }
          }
        }
      }

      security_config = {
        security_groups = {
          sg1 = {
            id = "..."
          }
        }
      }

      network_config = {
        subnets = {
          subn1 = {
            id = "..."
            availability_zone = "..."
            vpc_id = "..."
          }
          subn2 = {
            id = "..."
            availability_zone = "..."
            vpc_id = "..."
          }
        }
      }

      application_lb_config = {
        idle_timeout = 30

        http_config = {
          preserve_host_header = true
          enable_tls_version_and_cipher_suite_headers = true
        }
      }

      logging_config = {
        access_logs = {
          enabled = true
          bucket = "..."
          prefix = "lb_access_logs"
        }
      }

      dns_record_config = {
        type = "alias"
        name = "lb_alb"
        hosted_zone = {
          name = "mydomain.com"
        }
      }
    }

    lb_nlb = {
      listeners = {
        tg_nlb = {
          port = 8000
          protocol = "TLS"

          tls_options = {
            certificate = {
              existing = {
                arn = "..."
              }
            }
            alpn_policy = "HTTP2Optional"
          }

          rules = {
            forward_tg_nlb = {
              actions = [
                {
                  forward = {
                    target_groups = [
                      {
                        name = "tg_nlb"
                      }
                    ]
                  }
                }
              ]
            }
          }
        }
      }

      security_config = {
        security_groups = {
          sg1 = {
            id = "..."
          }
        }
      }

      network_config = {
        subnets = {
          subn1 = {
            id = "..."
            availability_zone = "..."
            vpc_id = "..."
          }
          subn2 = {
            id = "..."
            availability_zone = "..."
            vpc_id = "..."
          }
        }
      }

      network_lb_config = {
        enable_cross_zone_load_balancing = true

        dns_record_client_routing_policy = "partial_availability_zone_affinity"

        secondary_ips_auto_assigned_per_subnet = 1
      }

      tags = {
        additional_tag = "test"
      }
    }
  }

  target_group_config = {
    tg_nlb = {
      target_config = {
        protocol = "TCP"
        instance_port = 8000

        attachment = {
          autoscaling_groups = [
            "asg1"
          ]
        }
      }
    }

    tg_alb = {
      target_config = {
        protocol = "HTTP"
        instance_port = 80

        attachment = {
          autoscaling_groups = [
            "asg1"
          ]
        }
      }
    }
  }

  auto_scaling_config = {
    asg1 = {
      capacity = {
        max_size = 3
        min_size = 1
        desired_units = 2
      }

      placement = {
        subnets = {
          subn1 = {
            id = "..."
          }
        }
      }

      instance_config = {
        launch_template = {
          name = "lt1"
        }
      }
    }
  }

  launch_template_config = {
    lt1 = {
      ami = "ami-..."
      instance_type = "c5d.large"

      networking = {
        security_groups = {
          sec_group_1 = {
            id = "..."
          }
        }
      }

      key_pair_options = {
        existing = {
          key_name = "..."
        }
      }
    }
  }
}
```

## Modulos Secundarios

Este módulo se apoya en otros módulos preexistentes de este mismo paquete para optimizar la operación con él:

* `aws_create_ssh_keys`: utilizado para la creación de claves SSH para ser enlazadas a las Launch Templates. Es utilizado dos veces, una para validar los valores de entrada antes de la creación de ningún recurso, y otra para la creación de las claves.

## Filosofia de Diseño

Este módulo ha sido creado siguiendo buenas prácticas para optimizar el rendimiento y en cuanto la organización del código. Concretamente, las grandes reglas seguidas son las siguientes:

* **Variables de entrada**: en los valores que se solicitan al usuario se trata de que quede lo más claro posible aquello que está siendo configurado. Para ello algunos de los valores son movidos de posición con respecto a las ubicaciones que tienen en los recursos del provider AWS. Además las propiedades se encapsulan en objetos, para, por un lado, que queden configurados valores por defecto para la mayoría de opciones, y por otro que la organización de las propiedades en base a su categoría ayude a la limpieza del código Terraform que utilice este módulo. Por otro lado, cuando se solicitan IDs o ARNs, u otra información procedente de recursos del ecosistema AWS, se diseñan los valores de entrada para que la opción más sencilla sea utilizar un módulo Terraform de este paquete que cree dichos recursos.
* **Pre Checks**: este módulo hace uso del provider `null`, y sus recursos `null_resource`, para comprobar que la configuración de entrada es válida, con condiciones en dichos recursos usando `lifecycle.precondition`. Cada uno de los pre checks del módulo comprueba una sola cosa, y tiene un mensaje de error que detalla de manera concreta aquello que es validado, permitiendo al usuario actuar sobre el aspecto concreto donde se encuentra el problema. Si bien es posible que, debido a que cada pre check se encarga de una sola condición, el rendimiento del módulo puede verse afectado en comparación con otros módulos similares, hemos considerado que esta es la mejor manera y más segura y firme de construir el módulo, ya que de lo contrario, sería más probable la aparición de problemas de dependencias, y los mensajes de error no podrían ser tan concretos.
* **Dependencias**: el módulo gestiona las dependencias de manera que todos los pre checks son ejecutados antes de que ningún recurso de utilidad sea creado. De esta manera, el rollback en caso de fallos es más sencillo, y se previene la creación de infraestructura no funcionante. El archivo `pre-checks-main.tf` cuenta con recursos de tipo `null_resource` que actúan como un único punto donde todas las dependencias que cada recurso necesita son especificadas. De esa manera, es posible reutilizar dichos recursos para que varios objetos con la misma categoría dependan de un solo `null_resource`, en lugar de una lista potencialmente larga de recursos, y es más sencillo comprender el árbol de dependencias del módulo al completo. 
* **validate_only**: este módulo cuenta con una opción en los valores de entrada llamada `validate_only`, que cuando vale `true`, ejecuta el módulo y los pre checks, pero no crea ningún recurso de infraestructura útil. De esta manera es posible validar los valores de entrada a este módulo incluso de manera desatendida. Por ejemplo, si se desea diseñar un módulo que utilice las funcionalidades de este, es sensato asegurar primero que todos los valores de entrada son correctos antes de crear ningún recurso útil. Para ello, el nuevo módulo puede utilizar este módulo dos veces, una inicial con `validate_only = true`, y una segunda que dependa de la primera con `validate_only = false`. Así, la segunda ejecución solamente tendrá lugar en caso de que la primera haya resultado exitosa.
* **Fase Plan**: se ha tratado, en la medida de lo posible, de que tanta información como sea posible de los valores de salida sea visible y cuente con datos útiles incluso desde la fase de Plan (`terraform plan`), no solamente en la de Apply. De esa forma es posible, por ejemplo, construir otras estructuras de datos en código Terraform, como maps, donde las claves sean obtenidas a partir de los valores de salida de este módulo. Además, toda la información de los valores locales (salgo fragmentos de aquellos que están diseñados para ser valores de salida) es visible desde la fase del Plan, lo que ayuda con el troubleshooting del módulo.
* **Recursos de Infraestructura**: a la hora de crear recursos útiles que aportan a la infraestructura, se ha decidido utilizar valores locales para realizar las labores de computación, comprobación o pulido de la información, para que el código en los propios recursos sea lo más limpio posible. Solamente en caso de que el acceso a la información requerida esté restringido hasta la fase del Apply (lo que haría que los valores locales que nutren a los recursos de infraestructura no fueran completamente visibles hasta la fase de Apply) se incluyen operaciones o comprobaciones en los propios recursos, por ejemplo para obtener el ARN de otro recurso del que se depende.
* **Valores de Salida**: en cuanto al diseño de los valores que el módulo muestra sobre los recursos creados, éstos no son computados en el propio bloque `output`, sino en valores locales que son utilizados por `output.value`. De esta manera es posible crear unos valores de salida que utilicen la información mostrada por otros, dando al usuario dintintas maneras de obtener los datos, algo crucial en un módulo de uso genérico que puede ser utilizado en contextos variados.
* **Tests**: aparte de todo lo comentado anteriormente, se incluyen, en la carpeta `tests`, una serie de archivos que incluyen tests nativos de Terraform (ejecutados con el comando `terraform test`). Existen tests de unidad (los archivos cuyo nombre comienza por `unit`), encargados de validar los valores de entrada, y que se ejecutan en la fase del Plan, y tests de integración (los archivos cuyo nombre comienza por `integration`), que se ejecutan en la fase del Apply, donde los valores de entrada son correctos, y se valida el funcionamiento al completo del módulo, utilizando Mock Providers siempre que se puede, e incluyendo la palabra `mock` en el nombre del fichero en esos casos. En el caso de tests de integración que no utilizan Mock Providers, es necesario aportar un bloque `provider "aws"` válido en el propio archivo de los tests, y este módulo no lo incluye. 

## Backlog

* Implementar Load Balancers de tipo Gateway.
* En la opción `auto_scaling_config.instance_config.launch_template.version_behavior`, añadir un valor `default_version`, cuyo valor haga que, en lugar de utilizar la última versión del Launch Template, se utilice la de por defecto. Eso me obligará a añadir una variable de entrada en `launch_template_config` donde el usuario pueda indicar la versión por defecto, y editar el recurso `aws_launch_template` para utilizar la opción `default_version`.
* Implementar más opciones relacionadas con las Spot options de las Launch Templates.