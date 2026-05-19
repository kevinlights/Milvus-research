
# https://milvus.io/docs/zh/quickstart.md
# 我们使用 Milvus Lite，它是pymilvus 中包含的一个 python 库，可以嵌入到客户端应用程序中。Milvus 还支持在Docker和Kubernetes上部署，适用于生产用例。
pip index versions transformers
pip install transformers==4.57.6 # to fix new version no encode_plus issue
pip install pymilvus milvus_lite "pymilvus[model]" torch