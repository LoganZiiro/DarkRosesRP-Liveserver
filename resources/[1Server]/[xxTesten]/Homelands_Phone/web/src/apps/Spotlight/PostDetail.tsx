import { FC } from "react";
import { FaArrowLeft } from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import Post from "./Post";
import { useSpotlight } from "./index";
import { IGPost } from "./lib";

interface IPostDetail {
  post: IGPost;
  back?: any;
}

const PostDetail: FC<IPostDetail> = ({ post: p, back }) => {
  const { setPage } = useSpotlight();
  const backTo = back || { page: "main" };

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center gap-3 px-4 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button onClick={() => setPage(backTo)} className="back-btn">
          <FaArrowLeft />
        </button>
        <p className="text-lg">Beitrag</p>
      </header>

      <div className="flex-1 overflow-y-auto scrollbar-hide pb-16">
        <Post
          post={p}
          origin={{ page: "postDetail", post: p, back: backTo }}
          onDeleted={() => setPage(backTo)}
        />
      </div>
    </AppTemplate>
  );
};

export default PostDetail;
